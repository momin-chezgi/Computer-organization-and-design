## Instructions required in this problem:
1. `add` --> `l1 : add x28 , x20 , x25` (R-format)
2. `addi` --> `l1 : addi x9 , x6 , 0x600`(I-Format)
3. `beq` --> `l1 : beq x0 , x4 , l20` (B-Format)
4. `jal` --> `l1 : jal x0 , l5` (J-Format)
5. `jalr` --> `l1 : jalr x1 , 0x019 ( x25 ) ` (I-Format)
6. `lui` --> `l1 : lui x5 , 0x003d1` (U-Format)
7. `lw` --> `l1 : lw x0 , 0x332 ( x25 )` (I-Format)
8. `sw` --> `l1 : sw x25 , 0x00a ( x21 )` (S-Format)

> Note: By the time, we don't support the hexadecimal format of the immediate and output and it's binary. At the very end this will be changed by supporting hex.