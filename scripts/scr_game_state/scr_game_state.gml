function game_state_create(){
    return {
        tick: 0,
        status: MatchStatus.WAITING,
        winner: -1,
        
        countdown_ticks: 0,
        serve_direction: 1,
        
        players: [
            {
                id: 0,
                x: PADDLE_MARGIN,
                y: GAME_HEIGHT/2,
                score: 0,
                input: 0,
                connected: false
            },
            {
                id: 1,
                x: GAME_WIDTH - PADDLE_MARGIN,
                y: GAME_HEIGHT/2,
                score: 0,
                input: 0,
                connected: false
            }
        ],
        
        ball: {
            x: GAME_WIDTH/2,
            y: GAME_HEIGHT/2,
            vx: 0,
            vy: 0
        }
    };
}