function server_simulate_tick() {
    state.tick = (state.tick + 1) mod 4294967296;
    
    if (server_player_count() < MAX_PLAYERS) {
        if (state.status != MatchStatus.WAITING) {
            server_reset_match();
        }
        
        return;
    }
    
    switch (state.status) {
        case MatchStatus.WAITING:
            server_start_match();
            break;
        
        case MatchStatus.COUNTDOWN:
            state.countdown_ticks = max(0, state.countdown_ticks -1);
            
            if (state.countdown_ticks == 0) {
                state.status = MatchStatus.PLAYING;
                server_serve_ball(state.serve_direction);
                show_debug_message("[SERVER] Rally started");
            }
            
            break;
        
        case MatchStatus.PLAYING:
            server_simulate_paddles();
            server_simulate_ball();
            
            break;
        
        case MatchStatus.FINISHED:
            state.countdown_ticks = max(0, state.countdown_ticks - 1);
            
            if (state.countdown_ticks == 0) {
                server_start_match();
            }
            
            break;
    }
}

function server_reset_match() {
    state.status = MatchStatus.WAITING;
    state.winner = -1;
    
    state.countdown_ticks = 0;
    state.serve_direction = 1;
    
    for (var i = 0; i < array_length(state.players); i++) {
        var _player = state.players[i];
        _player.score = 0;
        _player.y = GAME_HEIGHT / 2;
        _player.input = PlayerDirection.IDLE;
    }
    
    server_reset_ball();
    server_reset_paddles();
    
    show_debug_message("[SERVER] Match reset - waiting for players");
}

function server_start_match() {
    server_reset_match();
    server_start_countdown(MATCH_COUNTDOWN_SECONDS, choose(-1, 1));
    
    
    show_debug_message("[SERVER] Starting new match");
}

function server_start_countdown(_seconds, _dir) {
    server_reset_ball();
    server_reset_paddles();
    
    state.status = MatchStatus.COUNTDOWN;
    state.countdown_ticks = _seconds * SERVER_TICK_RATE;
    
    state.serve_direction = _dir;
    show_debug_message("[SERVER] Countdown started: " + string(_seconds) + " seconds | Serve direction: " + string(_dir));
}

function server_award_point(_pid) {
    if (state.status != MatchStatus.PLAYING) {
        return;
    }
    
    if (_pid < 0 || _pid >= MAX_PLAYERS) {
        return
    }
    
    state.players[_pid].score++;
    
    show_debug_message("[SERVER] Player " + string(_pid) + " scored");
    show_debug_message("[SERVER] Score: " + string(state.players[0].score) + " - " + string(state.players[1].score));
    
    if (state.players[_pid].score >= WIN_SCORE) {
        server_finish_match(_pid);
        return;
    }
    
    var _dir = (_pid == 0) ? 1 : -1;
    server_start_countdown(POINT_COUNTDOWN_SECONDS, _dir);
}

function server_finish_match(_pid) {
    server_reset_ball();
    server_reset_paddles();
    
    state.status = MatchStatus.FINISHED;
    state.winner = _pid;
    state.countdown_ticks = MATCH_FINISHED_SECONDS * SERVER_TICK_RATE;
    
    show_debug_message("[SERVER] Winner: Player " + string(_pid));
    show_debug_message("[SERVER] Final score: " + string(state.players[0].score) + " - " + string(state.players[1].score))
}

function server_simulate_paddles() {
    var _half = PADDLE_HEIGHT/2;
    
    for (var i = 0; i < array_length(state.players); i++) {
        if (!sessions[i].connected) continue;
            
        var _player = state.players[i];
        _player.y = clamp(_player.y + _player.input * PADDLE_SPEED / SERVER_TICK_RATE, _half, GAME_HEIGHT - _half);
    }
}

function server_simulate_ball() {
    var _ball = state.ball;
    
    var _remaining = 1 / SERVER_TICK_RATE;
    
    for (var i = 0; i < 4 && _remaining > 0; i++) {
        var _hit_time = _remaining;
        var _hit_type = HitType.NONE;
        var _hit_pid = -1;
        
        if (_ball.vy < 0) {
            var _wall_time = (BALL_RADIUS - _ball.y) / _ball.vy;
            if (_wall_time >= 0 && _wall_time <= _hit_time) {
                _hit_time = _wall_time;
                _hit_type = HitType.ROOM_TOP;
            }
        } else if (_ball.vy > 0) {
            var _wall_time = (GAME_HEIGHT - BALL_RADIUS - _ball.y) / _ball.vy;
            if (_wall_time >= 0 && _wall_time <= _hit_time) {
                _hit_time = _wall_time;
                _hit_type = HitType.ROOM_BOTTOM;
            }
        }
        
        var _pid = -1;
        if (_ball.vx < 0) {
            _pid = 0;
        } else if (_ball.vx > 0) {
            _pid = 1;
        }
        
        if (_pid != -1) {
            var _player = state.players[_pid];
            
            if (_player.connected) {
                var _half_width = PADDLE_WIDTH/2;
                var _half_height = PADDLE_HEIGHT/2;
                
                var _face_x;
                
                if (_pid == 0) {
                    _face_x = _player.x + _half_width + BALL_RADIUS;
                } else {
                    _face_x = _player.x - _half_width -BALL_RADIUS;
                }
                
                var _paddle_time = (_face_x - _ball.x) / _ball.vx;
                if (_paddle_time >= 0 && _paddle_time <= _hit_time) {
                    var _impact_y = _ball.y + _ball.vy * _paddle_time;
                    var _top = _player.y - _half_height - BALL_RADIUS;
                    var _bottom = _player.y + _half_height + BALL_RADIUS;
                    
                    if (_impact_y >= _top && _impact_y <= _bottom) {
                        _hit_time = _paddle_time;
                        _hit_type = HitType.PADDLE;
                        _hit_pid = _pid;
                    }
                }
            }
        }
        
        _ball.x += _ball.vx * _hit_time;
        _ball.y += _ball.vy * _hit_time;
        _remaining = max(0, _remaining - _hit_time);
        
        switch (_hit_type) {
        	case HitType.ROOM_TOP:
                _ball.y = BALL_RADIUS;
                _ball.vy = abs(_ball.vy);
                break;
            
            case HitType.ROOM_BOTTOM:
                _ball.y = GAME_HEIGHT - BALL_RADIUS;
                _ball.vy = -abs(_ball.vy);
                break;
            
            case HitType.PADDLE:
                if (_hit_pid == 0) {
                    _ball.x = state.players[0].x + PADDLE_WIDTH / 2 - BALL_RADIUS;
                } else {
                    _ball.x = state.players[1].x - PADDLE_WIDTH / 2 - BALL_RADIUS;
                }
                
                server_reflect_ball(_hit_pid);
                break;
            
            case HitType.NONE:
                _remaining = 0;
                break;
        }
    }
    
    if (_ball.x < -BALL_RADIUS) {
        show_debug_message("[SERVER] Ball missed by Player 0");
        
        server_award_point(1);
        return;
    }
    
    if (_ball.x > GAME_WIDTH + BALL_RADIUS) {
        show_debug_message("[SERVER] Ball missed by Player 1");
        
        server_award_point(0);
        return;
    }
}

function server_reset_paddles() {
    for (var i = 0; i < array_length(state.players); i++) {
        var _player = state.players[i];
        _player.y = GAME_HEIGHT / 2;
        _player.input = PlayerDirection.IDLE;
    }
}

function server_reset_ball() {
    state.ball.x = GAME_WIDTH/2;
    state.ball.y = GAME_HEIGHT/2;
    
    state.ball.vx = 0;
    state.ball.vy = 0;
}

function server_serve_ball(_dir) {
    server_reset_ball();
    
    var _angle = 20 * choose(-1, 1);
    state.ball.vx = _dir * BALL_SPEED * dcos(_angle);
    state.ball.vy = BALL_SPEED * dsin(_angle);
}

function server_reflect_ball(_pid) { 
    var _ball = state.ball;
    var _player = state.players[_pid];
    
    var _half = PADDLE_HEIGHT/2;
    var _offset = (_ball.y - _player.y) / _half;
    
    _offset = clamp(_offset, -1, 1);
    
    var _angle = _offset * BALL_MAX_BOUNCE_ANGLE;
    var _dir = (_pid == 0) ? 1 : -1;
    
    _ball.vx = _dir * BALL_SPEED * dcos(_angle);
    _ball.vy = BALL_SPEED * dsin(_angle);
}