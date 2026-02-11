/*So here is some theory about direct memory access 
DMA is a specialised hardware module that transfers data between memory and peripherals without involving the CPU hence releaving the load on the CPU where it can parallel do some other mathematical computation without worrying about the data transportation from the peripherals 

AMBA(Advanced Microcontrollere Bus archictecture)
this is the bus architecture associated with the DMA and mcu:
1. AHB(Advanced High-Performance Bus)
this bus is used for the transportation of data from fast components i.e flash,cpu,ram
2.APB(Advanced Peripheral Bus)
this bus is used for the transportation of dat from relatively slow peripherals i.e uart timer adc

Transfer Method : Our Mcu uses Flow-Though transfer 
--> it reads data from the source and then stores in the DMA buffer 
waits for the destination register to be free and then writes data to the destination by the rule of FIFO

DMA structure 
--> Main unit -->DMA1(for slow peripherals on APB1) and DMA2(for fast peripherals on APB2/AHB)
-->Streams-->8 independent engines avaliable inside the controller
-->channels-->8 input lines connected to each stream 
-!constraints --> A stream can only listen to one channel at a time

Operation modes 
--> Direct mode ->Data is transferred immediately
                -! source and destination data widths must be equal
                -!! can only used for memory-to-memory or peripheral-to-peripheral transfers 
--> FIFO Mode   -> First in first out 
                -> uses small internal buffer(4 words deep)
                ->allows packing and unpacking to different data sizes 





WE ARE USING DMA1 STREAM 6
*/


.global DMA_Init



.equ RCC_BASE, 0x40023800
.equ DMA1_BASE, 0x40026000
.equ USART2_BASE, 0x40004400
.equ USART2_DR, 0x04
.equ DMA1_CR, 0xD0
.equ DMA1_NDTR, 0xD4
.equ DMA1_PAR, 0xD8
.equ DMA1_MOAR, 0xDC
.equ DMA1_HIFC, 0x0C
.equ RCC_AHB1ENR, 0x3


DMA_Init:
PUSH {R4,R5,LR}
MOV R4,R0
MOV R5,R1
// ENABLING THE CLOCK
LDR R0, =RCC_BASE
LDR R1,[R0,#RCC_AHB1ENR]
ORR R1,R1,#(1<<21)
STR R1,[R0,#RCC_AHB1ENR]

// DISABLING THE STREAM
LDR R0, =DMA1_BASE
LDR R1,[R0,#DMA1_CR]
BIC R1,R1,#(1<<0)
STR R1,[R0,#DMA1_CR]
wait_loop:
LDR R1,[R0,#DMA1_CR]
TST R1,#(1<<0)

BNE wait_loop

// CLEARING THE STATUS FLAGE 
LDR R0, =DMA1_BASE
LDR R1, = 0x003F0000
STR R1,[R0,#DMA1_HIFC]

// SETTING THE ROUTE
LDR R0, =DMA1_BASE
STR R4, [R0,#DMA1_MOAR]


LDR R2, =USART2_BASE
ADD R2,R2,#USART2_DR
STR R2,[R0,#DMA1_PAR]

LDR R0, = DMA1_BASE
STR R5, [R0,#DMA1_NDTR]

// CONFIGURING THE STREAM 

LDR R0, =DMA1_BASE

// CONTROLLING THE CHANNEL 4
LDR R1, [R0,#DMA1_CR]
BIC R1,R1,#(7<<25)
ORR R1,R1,#(4<<25)
// SETTING THE DIRECTION OF TRANSFER MEM-TO PERIPH IS 01
ORR R1,R1,#(01<<6)

// ENBLING THE MEMORY INCRIMENT
ORR R1,R1,#(1<<10)

// DISABLING THE PERIPHERAL INCREMENT
BIC R1,R1,#(1<<9)

STR R1,[R0,#DMA1_CR]

LDR R0, = DMA1_BASE
LDR R1,[R0,#DMA1_CR]
ORR R1,R1,#(1<<0)

STR R1,[R0,#DMA1_CR]

// DESTINATION ADDRESS 



POP {R4, R5, PC}





 






