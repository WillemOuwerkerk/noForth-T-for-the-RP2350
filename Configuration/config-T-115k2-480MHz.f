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

    FREEZE   = Save bootup image
    FREEZE2  = Save spare image
    COLD     = (Re)load bootup image
    COLD2    = (Re)load spare image

*)

hx D000,0000 @ 0= [if]
v: inside
    MAX-CLK
    dm 480,000,000  over !  cell+       \ PLL clock
    hx 150          over h! 2 +         \ Core voltage 1.7V
    hx 5021         over h! 2 +         \ PLL dividers
    4 dm 10 b+b     swap !              \ Peripheral & USB/ADC clock
    4 cfg @ [if]                        \ Is it a duo version?
        ramborder hx 3C44 + >r          \ MAX-CLK of core1
        MAX-CLK @+      r@  !           \ Copy clock table
        @+              r@ cell+  !
        @               r> cell+ cell+ !
    [then]
    dm 15,000   0 cfg 2 + h!            \ Set clock to 150MHz
    4 cfg @  abs  4 cfg !               \ Restart
    v: fresh
    config  led
[else]
     cr .( For use on core-0 only! )
[then]

\ freeze        \ Save new configuration, boots at startup & when you type COLD
\ freeze2       \ Save as spare system, boots when you type COLD2

\ End
