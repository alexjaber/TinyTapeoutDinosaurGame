module DinosaurGame #(
    parameter integer CLOCK_SPEED = 8_000_000
)(
    input wire jump,
    input wire [3:0] seed,
    input wire clk,
    input wire rst_n,
    output wire [3:0] rows,
    output wire [3:0] columns
); 
    localparam integer CYCLES_SCAN_TICK = CLOCK_SPEED / 1000;
    localparam integer CYCLES_GAME_TICK = CLOCK_SPEED;


    localparam integer SCAN_COUNTER_WIDTH = $clog2(CYCLES_SCAN_TICK + 1);
    localparam integer GAME_COUNTER_WIDTH = $clog2(CYCLES_GAME_TICK + 1);  
    localparam JUMP_DURATION_TICKS = 3'd4;
    localparam PLAYER_COLUMN_MASK = 8'b0100_0000;


    reg [SCAN_COUNTER_WIDTH - 1:0] scan_counter;  
    reg [GAME_COUNTER_WIDTH - 1:0] game_counter;
    reg [7:0] obstacle_row;
    reg [7:0] random_state;
    reg [2:0] jump_detection;
    reg [2:0] jump_duration;
    reg [1:0] scan_row;
    reg game_over;

    wire spawn_obstacle = (obstacle_row[1:0] == 2'b00) && (random_state[1:0] == 2'b11);

    // TODO: ponder on the jump state junk and think about why it dont work 
    wire jump_state = jump_detection[1] & ~jump_detection[2];
    wire in_air = jump_duration[1] || jump_duration[2]; 
    wire [7:0] obstacle_row_next = {obstacle_row[6:0], spawn_obstacle};
    wire scan_tick = (scan_counter >= CYCLES_SCAN_TICK - 1);
    wire game_tick = (game_counter >= CYCLES_GAME_TICK - 1);
    wire random_bit = random_state[7] ^ random_state[5] ^ random_state[4] ^ random_state[3];
    
    wire collision_now = (~in_air && obstacle_row[6]) || game_over;
    
    // ---------------- sequential logic ----------------
    always @(posedge clk) begin
        if (!rst_n) begin
            scan_counter   <= 0;
            game_counter   <= 0;
            scan_row       <= 2'd0;
            obstacle_row   <= 8'd0;
            jump_duration  <= 2'd0;
            jump_detection <= 3'b000;
            game_over      <= 1'b0;
            random_state   <= {(seed ^ 4'b1111), ~(seed ^ 4'b1111)};   // never all zeros  
                        
        end else begin
            random_state <= {random_state[6:0], random_bit};
            jump_detection <= {jump_detection[1:0], jump};

            // display scan timer
            if (scan_tick) begin
                scan_row <= scan_row + 2'd1;
                scan_counter <= 0;                
            end else begin
                scan_counter <= scan_counter + 1;  
            end

            // game step timer
            if (game_tick) begin 
                game_counter <= 0;               
            end else begin
                game_counter <= game_counter + 1'b1;
            end               

            // remember a press until the next game tick
            if (jump_state && !in_air) begin
                jump_duration <= JUMP_DURATION_TICKS;
            end 

            game_over <= collision_now;
            

            if (game_over) begin
                if (jump_state) begin
                    obstacle_row <= 8'd0;
                    jump_duration <= 2'd0;
                    game_over <= 1'b0;
                end
            end else if (game_tick) begin
                obstacle_row <= obstacle_row_next;
                if (in_air) jump_duration <= jump_duration - 1;
                
            end
        end
    end

    wire [7:0] upper_row_image = game_over ? 8'b1111_1111 : (in_air ? PLAYER_COLUMN_MASK : 8'b0000_0000);
    wire [7:0] lower_row_image = game_over ? 8'b0000_0000 : obstacle_row | (in_air ? 8'b0000_0000 : PLAYER_COLUMN_MASK);

    reg[3:0] column_pattern;
    always @* begin
        case (scan_row)
            2'd0:    column_pattern = upper_row_image[7:4];
            2'd1:    column_pattern = upper_row_image[3:0];
            2'd2:    column_pattern = lower_row_image[7:4];
            default: column_pattern = lower_row_image[3:0];
        endcase
    end

    assign rows = 4'b0001 << scan_row;
    assign columns = column_pattern;

endmodule