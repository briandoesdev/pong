if (!joined) {
    if (!join_rejected && current_time - last_join_request >= JOIN_RETRY_INTERVAL) {
        client_send_join_request();
    }
    
    exit;
}

var _dir = PlayerDirection.IDLE;
if (window_has_focus()) {
    var _up = keyboard_check(vk_up) || keyboard_check(ord("W"));
    var _down = keyboard_check(vk_down) || keyboard_check(ord("S"));
    
    if (_up && _down) {
        _dir = PlayerDirection.IDLE;
    }
    
    if (_up && !_down) {
        _dir = PlayerDirection.UP;
    }
    
    if (!_up && _down) {
        _dir = PlayerDirection.DOWN;
    }
}

client_send_input(_dir);