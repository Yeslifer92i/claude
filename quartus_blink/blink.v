// =====================================================================
//  blink.v  -  Clignotant LED pour FPGA Altera/Intel Cyclone IV E
// ---------------------------------------------------------------------
//  Divise l'horloge d'entree (50 MHz par defaut) pour faire clignoter
//  les LED a environ 1 Hz. Test de base pour valider carte + flash.
//
//  Adapte CLK_HZ / BLINK_HZ / NUM_LED / LED_ACTIVE_LOW a ta carte.
// =====================================================================
module blink #(
    parameter integer CLK_HZ         = 50_000_000, // frequence oscillateur carte
    parameter integer BLINK_HZ       = 1,          // frequence de clignotement voulue
    parameter integer NUM_LED        = 4,          // nombre de LED cablees
    parameter         LED_ACTIVE_LOW = 1'b1        // 1 = LED allumee au niveau bas
)(
    input  wire                 clk,      // horloge systeme
    input  wire                 rst_n,    // reset actif bas (bouton), optionnel
    output wire [NUM_LED-1:0]   led       // sorties LED
);

    // Nombre de cycles d'horloge pour une demi-periode de clignotement.
    // (une demi-periode = LED allumee, l'autre = LED eteinte)
    localparam integer HALF_PERIOD = CLK_HZ / (2 * BLINK_HZ);

    // Largeur de compteur suffisante pour compter jusqu'a HALF_PERIOD-1.
    localparam integer CNT_W = $clog2(HALF_PERIOD);

    reg [CNT_W-1:0] counter = {CNT_W{1'b0}};
    reg             state   = 1'b0;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            counter <= {CNT_W{1'b0}};
            state   <= 1'b0;
        end else if (counter == HALF_PERIOD[CNT_W-1:0] - 1'b1) begin
            counter <= {CNT_W{1'b0}};
            state   <= ~state;          // bascule l'etat -> clignotement
        end else begin
            counter <= counter + 1'b1;
        end
    end

    // Toutes les LED clignotent ensemble. Inversion si LED actives au niveau bas.
    wire [NUM_LED-1:0] pattern = {NUM_LED{state}};
    assign led = LED_ACTIVE_LOW ? ~pattern : pattern;

endmodule
