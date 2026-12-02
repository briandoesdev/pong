server_check_timeouts();
server_simulate_tick();

if (state.tick mod (SERVER_TICK_RATE / SNAPSHOT_RATE) == 0) {
    server_broadcast_state();
}