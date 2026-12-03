function decode_packet(_buffer, _size) {
    var _header = packet_read_header(_buffer, _size);
    
    if (is_undefined(_header)) {
        return undefined;
    }
    
    if (_header.version != PROTOCOL_VERSION) {
        show_debug_message("[DECODE] Received version: " + string(_header.version));
        show_debug_message("[DECODE] Expected version: " + string(PROTOCOL_VERSION));
        return undefined;
    }
    
    switch (_header.type) {
    	case PacketType.JOIN_REQUEST:
            if (_size != PacketSize.JOIN_REQUEST) {
                return undefined;
            }
            
            return {
                type: PacketType.JOIN_REQUEST
            };
        
        case PacketType.JOIN_RESPONSE:
            if (_size != PacketSize.JOIN_RESPONSE) {
                return undefined;
            }
            
            var _result = buffer_read(_buffer, buffer_u8);
            var _pid = buffer_read(_buffer, buffer_u8);
            
            return {
                type: PacketType.JOIN_RESPONSE,
                result: _result,
                player_id: _pid
            };
            
        case PacketType.PLAYER_INPUT:
            if (_size != PacketSize.PLAYER_INPUT) {
                return undefined;
            }
            
            var _seq = buffer_read(_buffer, buffer_u32);
            var _dir = buffer_read(_buffer, buffer_s8);
            
            return {
                type: PacketType.PLAYER_INPUT,
                sequence: _seq,
                direction: _dir
            };
            
        case PacketType.GAME_STATE:
            if (_size != PacketSize.GAME_STATE) {
                return undefined;
            }
            
            var _tick = buffer_read(_buffer, buffer_u32);
            var _status = buffer_read(_buffer, buffer_u8);
            
            var _p1_y = buffer_read(_buffer, buffer_f32);
            var _p2_y = buffer_read(_buffer, buffer_f32);
            
            var _ball_x = buffer_read(_buffer, buffer_f32);
            var _ball_y = buffer_read(_buffer, buffer_f32);
            
            var _p1_score = buffer_read(_buffer, buffer_u8);
            var _p2_score = buffer_read(_buffer, buffer_u8);
            
            var _winner = buffer_read(_buffer, buffer_s8);
            var _countdown_ticks = buffer_read(_buffer, buffer_u16);
            
            return {
                type: PacketType.GAME_STATE,
                tick: _tick,
                status: _status,
                players: [
                    {
                        y: _p1_y
                    },
                    {
                        y: _p2_y
                    }
                ],
                ball: {
                    x: _ball_x,
                    y: _ball_y
                },
                p1_score: _p1_score,
                p2_score: _p2_score,
                winner: _winner,
                countdown_ticks: _countdown_ticks
            };
            
        case PacketType.DISCONNECT:
            if (_size != PacketSize.DISCONNECT) {
                return undefined;
            }
            
            return {
                type: PacketType.DISCONNECT
            };
    }
    
    return undefined;
}