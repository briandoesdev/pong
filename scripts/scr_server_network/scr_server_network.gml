function server_find_session(_ip, _port) {
    for (var i = 0; i < array_length(sessions); i++) {
        var _session = sessions[i];
        
        if (_session.connected && _session.ip == _ip && _session.port == _port) {
            return i;
        }
    }
    
    return -1;
}

function server_find_free_slot() {
    for (var i = 0; i < array_length(sessions); i++) {
        if (!sessions[i].connected) {
            return i;
        }
    }
    
    return -1;
}

function server_player_count() {
    var _count = 0;
    
    for (var i = 0; i < array_length(sessions); i++) {
        if (sessions[i].connected) {
            _count++;
        }
    } 
    
    return _count;
}

function server_send_join_response(_ip, _port, _result, _pid) {
    var _size = encode_join_response(tx_buffer, _result, _pid);
    var _sent = network_send_udp_raw(server_socket, _ip, _port, tx_buffer, _size);
    
    if (_sent < 0) {
        show_debug_message("[SERVER] Failed to send join response");
    }
}

function server_handle_join(_ip, _port) {
    var _pid = server_find_session(_ip, _port);
    
    if (_pid != -1) {
        sessions[_pid].last_seen = current_time;
        server_send_join_response(_ip, _port, JoinResult.SUCCESS, _pid);
        
        return;
    }
    
    _pid = server_find_free_slot();
    
    if (_pid == -1) {
        server_send_join_response(_ip, _port, JoinResult.SERVER_FULL, 255);
        show_debug_message("[SERVER] Rejected client: Server full");
        
        return;
    }
    
    if (state.status != MatchStatus.WAITING) {
        server_send_join_response(_ip, _port, JoinResult.MATCH_IN_PROGRESS, 255);
        show_debug_message("[SERVER] Rejected client: Match in progress");
        
        return;
    }
    
    sessions[_pid] = {
        connected: true,
        ip: _ip,
        port: _port,
        last_seen: current_time,
        last_seq: -1,
        last_input: 0
    };
    
    state.players[_pid].connected = true;
    server_send_join_response(_ip, _port, JoinResult.SUCCESS, _pid);
    
    show_debug_message("[SERVER] Player " + string(_pid) + " joined from " + string(_ip) + ":" + string(_port));
    show_debug_message("[SERVER] Players: " + string(server_player_count()) + "/" + string(MAX_PLAYERS));
}

function server_remove_session(_pid) {
    if (_pid < 0 || _pid >= array_length(sessions)) {
        return;
    }
    
    if (!sessions[_pid].connected) {
        return;
    }
    
    sessions[_pid] = {
        connected: false,
        ip: "",
        port: 0,
        last_seen: 0,
        last_seq: -1,
        last_input: 0
    };
    
    state.players[_pid].connected = false;
    state.players[_pid].input = PlayerDirection.IDLE;
    
    show_debug_message("[SERVER] Player " + string(_pid) + " disconnected");
    show_debug_message("[SERVER] Players: " + string(server_player_count()) + "/" + string(MAX_PLAYERS));
    
    if (state.status != MatchStatus.WAITING) {
        show_debug_message("[SERVER] Match reset due to player disconnection");
    }
    
    server_reset_match();
}

function server_handle_packet(_packet, _ip, _port) {
    switch(_packet.type) {
        case PacketType.JOIN_REQUEST:
            server_handle_join(_ip, _port);
            break;
        
        case PacketType.PLAYER_INPUT:
            server_handle_input(_packet, _ip, _port);
            break;
        
        case PacketType.DISCONNECT:
            var _pid = server_find_session(_ip, _port);
            
            if (_pid != -1) {
                server_remove_session(_pid);
            }
            break;
    }
}

function server_handle_input(_packet, _ip, _port) {
    var _pid = server_find_session(_ip, _port);
    if (_pid == -1) {
        return;
    }
    
    var _dir = _packet.direction;
    
    if (_dir != PlayerDirection.UP && _dir != PlayerDirection.IDLE && _dir != PlayerDirection.DOWN) {
        return;
    }
    
    if (!sequence_is_newer(_packet.sequence, sessions[_pid].last_seq)) {
        return;
    }
    
    sessions[_pid].last_seq = _packet.sequence;
    sessions[_pid].last_seen = current_time;
    sessions[_pid].last_input = current_time;
    
    state.players[_pid].input = _dir;
}

function server_check_timeouts() {
    var _now = current_time;
    
    for (var i = 0; i < array_length(sessions); i++) {
        if (!sessions[i].connected) {
            continue;
        }
        
        if (_now - sessions[i].last_seen >= SESSION_TIMEOUT) {
            show_debug_message("[SERVER] Player " + string(i) + " timed out");
            
            server_remove_session(i);
            continue;
        }
        
        if (_now - sessions[i].last_input >= INPUT_TIMEOUT) {
            state.players[i].input = PlayerDirection.IDLE;
        }
    }
}

function server_broadcast_state() {
    if (server_player_count() == 0) {
        return;
    }
    
    var _size = encode_game_state(tx_buffer, state);
    
    for (var i = 0; i < array_length(sessions); i++) {
        if (!sessions[i].connected) {
            continue;
        }
        
        var _sent = network_send_udp_raw(server_socket, sessions[i].ip, sessions[i].port, tx_buffer, _size);
        if (_sent < 0) {
            show_debug_message("[SERVER] Failed to send state");
        }
    }
}