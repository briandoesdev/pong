function client_send_join_request() {
    var _size = encode_join_request(tx_buffer);
    var _sent = network_send_udp_raw(client_socket, server_address, server_port, tx_buffer, _size);
    
    last_join_request = current_time;
    
    if (_sent < 0) {
        show_debug_message("[CLIENT] Failed to send join request");
        return;
    }
    
    show_debug_message("[CLIENT] Join request sent");
}

function client_handle_join_response(_packet) {
    if (joined) {
        return;
    }
    
    switch (_packet.result) {
    	case JoinResult.SUCCESS:
            if (_packet.player_id != 0 && _packet.player_id != 1) {
                return;
            }
            
            joined = true;
            pid = _packet.player_id;
            connection_status = "Connected";
            
            state.players[pid].connected = true;
            show_debug_message("[CLIENT] Joined server as player " + string(pid));
            
            break;
        
        case JoinResult.SERVER_FULL:
            join_rejected = true;
            connection_status = "Server full";
            break;
        
        case JoinResult.MATCH_IN_PROGRESS:
            join_rejected = true;
            connection_status = "Match in progress";
            break;
        
        case JoinResult.VERSION_MISMATCH:
            join_rejected = true;
            connection_status = "Protocol version mismatch";
            break;
    }
}

function client_handle_packet(_packet) {
    switch (_packet.type) {
    	case PacketType.JOIN_RESPONSE:
            client_handle_join_response(_packet);
            break;
        
        case PacketType.GAME_STATE:
            client_handle_game_state(_packet);
            break;
    }
}

function client_send_disconnect() {
    var _size = encode_disconnect(tx_buffer);
    network_send_udp_raw(client_socket, server_address, server_port, tx_buffer, _size);
}

function client_send_input(_dir) {
    input_seq = (input_seq + 1) mod 4294967296;
    
    var _size = encode_player_input(tx_buffer, input_seq, _dir);
    var _sent = network_send_udp_raw(client_socket, server_address, server_port, tx_buffer, _size);
    
    if (_sent < 0) {
        show_debug_message("[CLIENT] Failed to send input");
    }
}

function client_handle_game_state(_packet) {
    if (!joined || !sequence_is_newer(_packet.tick, last_state_tick)) {
        return;
    }
    
    last_state_tick = _packet.tick;
    last_state_received = current_time;
    
    state.tick = _packet.tick;
    state.status = _packet.status;
    state.countdown_ticks = _packet.countdown_ticks;
    
    for (var i = 0; i < array_length(state.players); i++) {
        state.players[i].y = _packet.players[i].y;
    }
    
    state.players[0].score = _packet.p1_score;
    state.players[1].score = _packet.p2_score;
    
    state.ball.x = _packet.ball.x;
    state.ball.y = _packet.ball.y;
    
    state.winner = _packet.winner;
}