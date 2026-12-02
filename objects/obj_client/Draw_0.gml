// ------------------------------------
// Connection Screen
// ------------------------------------

if (!joined || last_state_tick == -1) {
    draw_clear(c_black);
    
    draw_set_colour(c_white);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    
    draw_text(room_width/2, room_height/2 - 80, "Pong");
    draw_text(room_width/2, room_height/2 - 40, server_address + ":" + string(server_port));
    
    if (joined) {
        draw_set_colour(c_lime);
    }
    else if (join_rejected) {
        draw_set_colour(c_red);
    }
    else {
        draw_set_colour(c_yellow);
    }
    
    draw_text(room_width/2, room_height/2, connection_status);
    
    draw_set_colour(c_white);
    
    if (joined) {
        draw_text(room_width/2, room_height/2 + 40, "Player ID: " + string(pid));
    }
    
    exit;
}

// ------------------------------------
// Gameplay Background
// ------------------------------------
draw_clear(c_black);
draw_set_alpha(1);

// ------------------------------------
// Center Line
// ------------------------------------
draw_set_colour(c_dkgray);

for (var i = 0; i < GAME_HEIGHT; i += 24) {
    draw_rectangle(GAME_WIDTH / 2 - 1, i, GAME_WIDTH / 2 + 1, min(i + 12, GAME_HEIGHT), false);
}

// ------------------------------------
// Paddles
// ------------------------------------
for (var i = 0; i < array_length(state.players); i++) {
    var _player = state.players[i];
    
    draw_set_colour(i == pid ? c_aqua : c_white);
    
    draw_rectangle(_player.x - PADDLE_WIDTH / 2, _player.y - PADDLE_HEIGHT / 2, _player.x + PADDLE_WIDTH / 2, _player.y + PADDLE_HEIGHT / 2, false);
}

// ------------------------------------
// Ball
// ------------------------------------
draw_set_colour(c_white);

draw_circle(state.ball.x, state.ball.y, BALL_RADIUS, false);

// ------------------------------------
// Scores
// ------------------------------------
draw_set_halign(fa_center);
draw_set_valign(fa_top);

draw_text(GAME_WIDTH / 4, 24, string(state.players[0].score));
draw_text(GAME_WIDTH * 3 / 4, 24, string(state.players[1].score));

// ------------------------------------
// Connection details
// ------------------------------------
draw_set_halign(fa_left);

draw_text(48, 12, "Status: " + connection_status);
draw_text(48, 30, "Player ID: " + string(pid));
draw_text(48, 48, "Server tick: " + string(last_state_tick));
draw_text(48, 66, "Snapshot age: " + string(current_time - last_state_received) + "ms");
