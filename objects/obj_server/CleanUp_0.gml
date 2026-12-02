if (server_socket >= 0) {
    network_destroy(server_socket);
    server_socket = -1;
}

if (buffer_exists(tx_buffer)) {
    buffer_delete(tx_buffer);
}