global.config = parse_startup_arguments();
game_set_speed(SERVER_TICK_RATE, gamespeed_fps);

if (global.config.server) {
    show_debug_message("[BOOT] Starting in SERVER mode");
    
    draw_enable_drawevent(false);
    room_goto(rm_server);
} else {
    show_debug_message("[BOOT] Starting in CLIENT mode");
    
    room_goto(rm_client);
}