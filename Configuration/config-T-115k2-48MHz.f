(* Changing the configuration of noForth T solo & duo

    0 CFG  = Switch S? & LED & clock frequency in 10kHz steps
    1 CFG  = Used UART address
    2 CFG  = Baudrate in bits per second
    3 CFG  = GPIO input address register
    4 CFG  = Boot method

    GROW   = Resize noForth with the number of bytes from the stack

Valid data for these parameters are:
    Clock       = 48 MHz to 480 MHz the max. is the selected PLL output freq.
    Uart        = Used UART address
    Baudrate    = Any baudrate like 9600, 115200 until 921600 was tested ok
    S? pin      = GPIO 24, but any free GPIO pin will do
    S? address  = GPIO input address register
    Boot        = 0 = noForth t solo
                  1/-1 = noForth t duo

    FREEZE   = Save bootup images
    FREEZE2  = Save spare images
    COLD     = (Re)load bootup images
    COLD2    = (Re)load spare images

*)

hx D000,0000 @ 0= [if]
    v: inside
    MAX-CLK
    dm 48,000,000   over !  cell+       \ PLL clock
    hx 90           over h! 2 +         \ Core voltage 1.0V
    hx 3C53         over h! 2 +         \ PLL dividers
    1 1 b+b         swap !              \ Peripheral & USB/ADC clock
    4 cfg @ [if]                        \ Is it a duo version?
        ramborder hx 3C44 + >r          \ MAX-CLK of core1
        MAX-CLK @+      r@  !           \ Copy clock table
        @+              r@ cell+  !
        @               r> cell+ cell+ !
    [then]
    max-clk @ dm 10000 /  0 cfg 2 + h!  \ Set maximum clock freq.
    4 cfg @  abs  4 cfg !               \ Restart
    v: fresh
    config  led
[else]
     cr .( For use on core-0 only! )
[then]

\ freeze        \ Save new configuration, boots at startup & when you type COLD
\ freeze2       \ Save as spare system, boots when you type COLD2

\ End
