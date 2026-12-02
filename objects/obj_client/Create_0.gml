show_debug_message("[CLIENT] Initializing...");
window_set_caption("Pong - Client");

state = game_state_create();
joined = false;
join_rejected = false;
pid = -1;
input_seq = 0;
last_state_tick = -1;
last_state_received = 0;

last_join_request = 0;
connection_status = "Connecting...";

server_address = global.config.address;
server_port = global.config.port;

tx_buffer = buffer_create(PACKET_BUFFER_SIZE, buffer_fixed, 1);
client_socket = network_create_socket(network_socket_udp);

if (client_socket < 0) {
    show_debug_message("[CLIENT] Failed to create socket");
    game_end();
    
    exit;
}

client_send_join_request();