draw_enable_drawevent(false);
show_debug_message("[SERVER] Initializing...");

randomise();
state = game_state_create();

sessions = [
    {
        connected: false,
        ip: "",
        port: 0,
        last_seen: 0,
        last_seq: -1,
        last_input: 0
    },
    {
        connected: false,
        ip: "",
        port: 0,
        last_seen: 0,
        last_seq: -1,
        last_input: 0
    }
];

tx_buffer = buffer_create(PACKET_BUFFER_SIZE, buffer_fixed, 1);
server_socket = network_create_server_raw(network_socket_udp, global.config.port, MAX_PLAYERS);

if (server_socket < 0) {
    show_debug_message("[SERVER] Failed to create socket!")
    game_end();
    
    exit;
}

show_debug_message("[SERVER] Listening on " + string(global.config.port) + "/udp");