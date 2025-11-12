                title   xonix
                p286
                model   small
;
; Legende:
; This programm contens three tasks: task_1 moves all balls,
; task_2 moves the Face and main_task check the byte "alarm".
; Here bit 0 - a ball has meeted the Face or "Trace",
;      bit 1 - the Face has returned to home,
;      bit 8 - is setted by cheking from the main_task.
;--------------------------------------------------------------------------
;                         Define constants.                               -
;--------------------------------------------------------------------------
;
;   Types of system segment descriptors:
;
;reserved       equ     0h                      ;Not allowed.
ftss286         equ     1h                      ;Free TSS 80286.
ldt_            equ     2h                      ;LDT.
btss286         equ     3h                      ;Busy TSS 80286.
proc286         equ     4h                      ;Procedure gate 80286.
task286         equ     5h                      ;Task gate 80286.
int286          equ     6h                      ;Interrupt gate 80286.
trap286         equ     7h                      ;Trap gate 80286.
;reserved       equ     8h                      ;Not allowed.
ftss386         equ     9h                      ;Free TSS 80386.
;reserved       equ    0ah                      ;Reserved.
btss386         equ    0bh                      ;Busy TSS 80386.
proc386         equ    0ch                      ;Procedure gate 80386.
;reserved       equ    0dh                      ;Reserved.
int386          equ    0eh                      ;Interrupt gate 80386.
trap386         equ    0fh                      ;Trap gate 80386.
present         equ    80h                      ;Present bit.
;
sseg            segment word use16 stack 'stack'
                dw      100h    dup (?)          ;For initialization.
sseg            ends
dseg            segment para use16 'data'       ;Segment of datas.
;--------------------------------------------------------------------------
;                         Define structurs.                               -
;--------------------------------------------------------------------------
ball            struc
ball_coord      dw      ?               ;Current coordinate of a ball.
direction_row   db      ?               ;Inc/dec for rows
direction_col   db      ?               ;and columnes.
present_ball    db      ?               ;Present flag.
ball            ends
;Structur of descriptor.
descriptor      struc
limit_l         dw      ?               ;Limit bytes  0...15
base_l          dw      ?               ;Low word of base.
base_h1         db      ?               ;Base bits 16...23
access          db      ?               ;Access byte.
limit_h         db      ?               ;G,D bits and limit 16...19
base_h2         db      ?               ;Base bits 24...31.
descriptor      ends
;Structur of gate.
gate            struc
offset_l        dw      ?               ;Offset bits 0...15.
selector        dw      ?               ;Selector
parameters      db      ?               ;Quantity of parameters.
access          db      ?               ;Access byte.
offset_h        dw      ?               ;Offset bits 16...31.
gate            ends
;Structur of TSS.
tss             struc
link            dw      0               ;Link field.
sp0             dw      0               ;SP for level 0.
ss0             dw      0               ;SS for level 0.
sp1             dw      0               ;SP for level 1.
ss1             dw      0               ;SS for level 1.
sp2             dw      0               ;SP for level 2.
ss2             dw      0               ;SS for level 2.
ip_             dw      0               ;Register IP.
flags_          dw      0               ;Register FLAGS.
ax_             dw      0               ;Register AX.
cx_             dw      0               ;Register CX.
dx_             dw      0               ;Register DX.
bx_             dw      0               ;Register BX.
sp_             dw      0               ;Register SP.
bp_             dw      0               ;Register BP.
si_             dw      0               ;Register SI.
di_             dw      0               ;Register DI.
es_             dw      0               ;Segment register ES.
cs_             dw      0               ;Segment register CS.
ss_             dw      0               ;Segment register SS.
ds_             dw      0               ;Segment register DS.
ldtr            dw      0               ;Register LDT.
tss             ends
;--------------------------------------------------------------------------
;               Global descriptor table:                                 --
;--------------------------------------------------------------------------
gdt             label   byte
gdt_0           descriptor <0,0,0,0,0,0>
gdt_gdt         descriptor <gdt_size-1,,,90h,0,0>
gdt_idt         descriptor <idt_size-1,,,90h,0,0>
gdt_ds          descriptor <dseg_size-1,,,92h,0,0>
gdt_es          descriptor <0fffh,8000h,0bh,92h,0,0>
gdt_ss          descriptor <1f7h,,,96h,0,0>
gdt_cs          descriptor <cseg_size-1,,,9eh,0,0>
gdt_int15h      descriptor <>
gdt_main_tss    descriptor <2ch,,,present or ftss286,0,0>
gdt_task1_tss   descriptor <2ch,,,present or ftss286,0,0>
gdt_task2_tss   descriptor <2ch,,,present or ftss286,0,0>
gdt_size=$-gdt
;--------------------------------------------------------------------------
;               Interrupts descriptors table:                            --
;--------------------------------------------------------------------------
idt             label   byte
;       Exceptions 0...1fh (we have or make no exceptions):
gate00          gate <>
gate01          gate <>
gate02          gate <>
gate03          gate <>
gate04          gate <>
gate05          gate <>
gate06          gate <>
gate07          gate <>
gate08          gate <>
gate09          gate <>
gate0a          gate <>
gate0b          gate <>
gate0c          gate <>
gate0d          gate <>
gate0e          gate <>
gate0f          gate <>
gate10          gate <>
gate11          gate <>
gate12          gate <>
gate13          gate <>
gate14          gate <>
gate15          gate <>
gate16          gate <>
gate17          gate <>
gate18          gate <>
gate19          gate <>
gate1a          gate <>
gate1b          gate <>
gate1c          gate <>
gate1d          gate <>
gate1e          gate <>
gate1f          gate <>
;       Hardware interrupts 20h...27h
gate20          gate <offset cseg:timer,30h,0,present or int286,0>
gate21          gate <offset cseg:keyboard,30h,0,present or int286,0>
gate22          gate <offset cseg:dummy_iret0,30h,0,present or int286,0>
gate23          gate <offset cseg:dummy_iret0,30h,0,present or int286,0>
gate24          gate <offset cseg:dummy_iret0,30h,0,present or int286,0>
gate25          gate <offset cseg:dummy_iret0,30h,0,present or int286,0>
gate26          gate <offset cseg:dummy_iret0,30h,0,present or int286,0>
gate27          gate <offset cseg:dummy_iret0,30h,0,present or int286,0>
;       Hardware interrupts 28h...2fh
gate28          gate <offset cseg:dummy_iret1,30h,0,present or int286,0>
gate29          gate <offset cseg:dummy_iret1,30h,0,present or int286,0>
gate2a          gate <offset cseg:dummy_iret1,30h,0,present or int286,0>
gate2b          gate <offset cseg:dummy_iret1,30h,0,present or int286,0>
gate2c          gate <offset cseg:dummy_iret1,30h,0,present or int286,0>
gate2d          gate <offset cseg:dummy_iret1,30h,0,present or int286,0>
gate2e          gate <offset cseg:dummy_iret1,30h,0,present or int286,0>
gate2f          gate <offset cseg:dummy_iret1,30h,0,present or int286,0>
idt_size=$-idt
;--------------------------------------------------------------------------
;               Task state segments:                                     --
;--------------------------------------------------------------------------
main_tss        tss     <>              ;TSS for main task.
task1_tss       tss     <>              ;TSS for task 1.
task2_tss       tss     <>              ;TSS for task 2.
;--------------------------------------------------------------------------
;               Balls:                                                   --
;--------------------------------------------------------------------------
ball01          ball    <?,?,?,?>       ;Ball number 1.
ball02          ball    <?,?,?,?>       ;Ball number 2.
ball03          ball    <?,?,?,?>       ;Ball number 3.
ball04          ball    <?,?,?,?>       ;Ball number 4.
ball05          ball    <?,?,?,?>       ;Ball number 5.
ball06          ball    <?,?,?,?>       ;Ball number 6.
ball07          ball    <?,?,?,?>       ;Ball number 7.
ball08          ball    <?,?,?,?>       ;Ball number 8.
ball09          ball    <?,?,?,?>       ;Ball number 9.
ball10          ball    <?,?,?,?>       ;Ball number 10.
ball11          ball    <?,?,?,?>       ;Ball number 11.
ball12          ball    <?,?,?,?>       ;Ball number 12.
;--------------------------------------------------------------------------
;               Stacks:                                                  --
;--------------------------------------------------------------------------
                dw      100h    dup     (?)
main_tss_stack  label   word                    ;Stack for main task.
                dw      100h    dup     (?)
task1_stack     label   word                    ;Stack for task 1.
                dw      100h    dup     (?)
task2_stack     label   word                    ;Stack for task 2.
;-------------------------------------------------------------------------
;               Messages:                                               --
;-------------------------------------------------------------------------
pm_already      db      'Cannot run: processor is already '
                db      'in protected mode.$'
unable_pm       db      'Cannot run: unable enter to protected mode.$'
game_over       db      'G A M E   O V E R!Congratulation!'
                db      'Press Enter to play once more or Esc to exit'
inv             db      'Press F1 to view info or Enter to play game'
info            db      '   The program XONIX is the demonstration program '
                db      "to show the processor's",13,10
                db      'protected mode. It runs with CPU 80286 or higher '
                db      'and VGA color adaptor.',13,10
                db      '   The program used a multi-tasking system:',13,10
                db      ' the task 1 moves all the balls,',13,10
                db      ' the task 2 moves "the Face",',13,10
                db      ' the main task initializes the game, checks '
                db      'current state and changes levels.',13,10,10
                db      '   The player must divorse all the balls on the '
                db      'screen used cursor keys.',13,10
                db      '   Next level has one ball more.',13,10
                db      '   There are 11 levels '
                db      '(the game begins from 2th level).',13,10,10
                db      '   Written by Igor Zirelson, with '
                db      'Borland Turbo Assembler 3.0.',13,10
                db      '   (C) Computer Research, 1996. '
                db      'All Rights Reserved.',13,10,10,10,10
                db      '           Press any key to play the game...$'
level           db      'Current level:'
sublevel        db      'Sublevel:'
header          db      '    þþþþ       þþþþ   þþþþþ      þþþþ       þþþþ'
                db      '  þþþþþþ þþþþ       þþþþ',13,10
                db      '      þþ       þþ   þþ     þþ     þþþ        þþ'
                db      '     þþ     þþ       þþ',13,10
                db      '       þþ     þþ   þþ       þþ    þþ þ       þþ'
                db      '     þþ      þþ     þþ',13,10
                db      '        þþ   þþ    þþ       þþ    þþ  þ      þþ'
                db      '     þþ       þþ   þþ',13,10
                db      '         þþ þþ     þþ       þþ    þþ   þ     þþ'
                db      '     þþ        þþ þþ',13,10
                db      '          þþþ      þþ       þþ    þþ    þ    þþ'
                db      '     þþ         þþþ',13,10
                db      '         þþ þþ     þþ       þþ    þþ     þ   þþ'
                db      '     þþ        þþ þþ',13,10
                db      '        þþ   þþ    þþ       þþ    þþ      þ  þþ'
                db      '     þþ       þþ   þþ',13,10
                db      '       þþ     þþ   þþ       þþ    þþ       þ þþ'
                db      '     þþ      þþ     þþ',13,10
                db      '      þþ       þþ   þþ     þþ     þþ        þþþ'
                db      '     þþ     þþ       þþ',13,10
                db      '    þþþþ       þþþþ   þþþþþ      þþþþ       þþþþ'
                db      '  þþþþþþ þþþþ       þþþþ',13,10
;-------------------------------------------------------------------------
;               Variables:                                              --
;-------------------------------------------------------------------------
next_task       dw      00h             ;Next task.
next_selector   dw      40h             ;Selector for next task.
cur_level       db      ?               ;Current level.
cur_sublevel    db      ?               ;Current sublevel.
key             db      0               ;Readed key scan-code.
closed_symbol   db      ?               ;By moving the Face.
face_position   dw      ?               ;Current position of the Face.
home_face       db      ?               ;0 - the Face is at home.
attribut        db      1fh
real_ss         dw      ?               ;SS for real mode.
delay           db      ?               ;Delay time.
clock           db      0               ;Count for timer.
alarm           db      ?               ;Meeting on the field.
ball_count      dw      ?               ;How many balls are on the field?
dseg_size=$-dseg
dseg            ends
cseg            segment para use16 'code'       ;Code segment.
cseg_begin=$
        assume cs:cseg,ds:dseg,ss:sseg,es:nothing
;-------------------------------------------------------------------------
;               Start of program:                                       --
;-------------------------------------------------------------------------
start           proc    far
                cld
                mov     ax,dseg
                mov     ds,ax
                smsw    ax              ;Get state word.
                test    ax,1            ;Are we in PM?
                jz      start1          ;No.
                lea     dx,pm_already   ;Yes. Write the error message
                mov     ah,9
                int     21h
                mov     ah,4ch          ;and exit.
                int     21h
;Show the header.
start1:         mov     ax,3            ;Clear the screen.
                int     10h
                mov     ax,ds
                mov     es,ax
                mov     ax,1300h
                lea     bp,header
                mov     cx,778
                mov     dx,0700h
                mov     bx,0fh
                int     10h             ;Show the header.
                lea     bp,inv
                mov     cx,43
                mov     dx,170fh
                mov     bx,0eh
                int     10h
def:            mov     ax,0
                int     16h             ;What is pressed?
                cmp     ah,3bh          ;Is it F1?
                jne     def1            ;No.
                mov     ax,3            ;Yes. Show info.
                int     10h             ;Clear screen
                lea     dx,info         ;and show the text.
                mov     ah,9h
                int     21h
                mov     ax,0            ;Waiting for any key...
                int     16h
                jmp     start2          ;To the begin of the game.
def1:           cmp     ah,1ch
                je      start2
                jmp     def
;Cursor - left up.
start2:         mov     ah,2
                mov     dx,0
                mov     bx,dx
                int     10h
;The default typeamatic rate and delay are too slow for us.
;We set the high speed.
                mov     ax,0305h        ;BIOS function.
                xor     bx,bx           ;Rate=30, delay=1/4 sec.
                int     16h             ;BIOS int 16h.
;-------------------------------------------------------------------------
;               Fulling GDT:                                            --
;-------------------------------------------------------------------------
;a) GDT descriptor,
                mov     ax,ds           ;Get data segment address.
                mov     dl,ah           ;Convert to 5 bytes.
                shr     dl,4
                shl     ax,4
                mov     si,ax           ;Store in SI
                mov     di,dx           ;and DI.
                add     ax,offset gdt   ;Get the begin of the GDT.
                adc     dl,0
                mov     bx,offset gdt_gdt
                mov     [bx.base_l],ax
                mov     [bx.base_h1],dl
;b) IDT descriptor,
                mov     ax,si
                mov     dx,di
                add     ax,offset idt   ;Get the begin of the IDT.
                adc     dl,0
                mov     bx,offset gdt_idt
                mov     [bx.base_l],ax
                mov     [bx.base_h1],dl
;c) DS descriptor,
                mov     ax,si
                mov     dx,di
                mov     bx,offset gdt_ds
                mov     [bx.base_l],ax
                mov     [bx.base_h1],dl
;d) CS descriptor,
                mov     bx,offset gdt_cs
                mov     ax,cs
                mov     dl,ah
                shr     dl,4
                shl     ax,4
                mov     [bx.base_l],ax
                mov     [bx.base_h1],dl
;e) SS descriptors,
                mov     bx,offset gdt_ss
                mov     ax,ss
                mov     dl,ah
                shr     dl,4
                shl     ax,4
                mov     [bx.base_l],ax
                mov     [bx.base_h1],dl
;f) TSS descriptors
                mov     ax,si
                mov     dx,di
                add     ax,offset main_tss
                adc     dx,0
                mov     bx,offset gdt_main_tss
                mov     [bx.base_l],ax
                mov     [bx.base_h1],dl
                mov     ax,si
                mov     dx,di
                add     ax,offset task1_tss
                adc     dx,0
                mov     bx,offset gdt_task1_tss
                mov     [bx.base_l],ax
                mov     [bx.base_h1],dl
                mov     ax,si
                mov     dx,di
                add     ax,offset task2_tss
                adc     dx,0
                mov     bx,offset gdt_task2_tss
                mov     [bx.base_l],ax
                mov     [bx.base_h1],dl
;g) and TSS's of task_1 and task_2. The main_task stores its context
;   itself is its TSS (descriptor 40h).
                mov     bx,offset task1_tss
                mov     [bx.ip_],offset cs:task1
                mov     [bx.cs_],30h    ;All tasks use one code segment.
                mov     [bx.es_],20h    ;ES is with video memory assumed.
                mov     [bx.ds_],18h
                mov     [bx.ss0],18h    ;We have made stacks in data segment.
                mov     [bx.sp0],offset ds:task1_stack
                mov     [bx.ss_],18h
                mov     [bx.sp_],offset ds:task1_stack
                mov     bx,offset task2_tss
                mov     [bx.ip_],offset cs:task2
                mov     [bx.cs_],30h    ;All tasks use one code segment.
                mov     [bx.es_],20h    ;ES is with video memory assumed.
                mov     [bx.ds_],18h
                mov     [bx.ss0],18h    ;We have made stacks in data segment.
                mov     [bx.sp0],offset ds:task2_stack
                mov     [bx.ss_],18h
                mov     [bx.sp_],offset ds:task2_stack
;-------------------------------------------------------------------------
;               Preparing return to DOS:                                --
;-------------------------------------------------------------------------
                push    ds              ;Write in BIOS DATA AREA address
                mov     ax,40h          ;of return into real mode.
                mov     ds,ax
                mov     word ptr ds:[67h],offset shutdown_return
                mov     word ptr ds:[69h],cs
                pop     ds
;-------------------------------------------------------------------------
;               Enter to protected mode:                                --
;-------------------------------------------------------------------------
                cli                     ;Interrupts disabled.
                mov     al,8fh
                out     70h,al          ;The unmasked interrupts too.
                jmp     delay1
delay1:         mov     al,5
                out     71h,al
                mov     real_ss,ss      ;Saving real mode stack segment.
                push    ds
                pop     es              ;Preparing input datas for int 15h.
                lea     si,gdt          ;Our GDT.
                mov     bx,2028h        ;New IRQ interrupts.
                mov     ax,8900h        ;Function 89h.
                mov     cx,0ffffh       ;Waiting for all keyboard interrupts.
                loop    $
                int     15h             ;Enter to protected mode.
                jnc     pm              ;Are we in PM?
                lea     dx,unable_pm    ;No. Show error message
                mov     ah,9h
                int     21h
                mov     ah,4ch
                int     21h             ;and exit.
;-------------------------------------------------------------------------
;               Initializing the protected mode:                        --
;-------------------------------------------------------------------------
pm:             mov     ax,0            ;We have no LDT.
                lldt    ax
                clts                    ;Tasks are no enabled yet.
                ltr     ds:next_selector;Current task selector.
                mov     ax,18h          ;We have our own stack in the data
                mov     ss,ax           ;segment.
                mov     bx,offset dseg:main_tss_stack
                mov     sp,bx
        assume cs:cseg,ds:dseg,ss:dseg
                cli
                in      al,21h          ;Enable the unmasked interrupts.
                and     al,0fch
                out     21h,al
                cli                     ;All the interrupts are disabled.
;IRQ0 frequency 18,2/sec is for our application too low. We set
;a higher frequency about 1700/sec.
                mov     al,00110110b    ;Prepare channel 2 in 8259.
                out     43h,al
                mov     ax,700          ;For new frequency.
                out     40h,al          ;Sending the low byte.
                xchg    al,ah           ;Taking the high byte.
                out     40h,al          ;Sending it.
                jmp     main_task       ;To the game.
;-------------------------------------------------------------------------
;                The point of exit out of the programm:                 --
;-------------------------------------------------------------------------
exit:           mov     al,0feh         ;CPU shutdown.
                out     64h,al
delay2:         hlt
                jmp     delay2
;This point is already written in BIOS DATA AREA.
label           shutdown_return far
                mov     ax,dseg
                mov     ds,ax
        assume  ds:dseg
                mov     ss,real_ss
                mov     al,0d1h         ;Disable A20h.
                out     64h,al
                mov     al,0ddh
                out     60h,al
                mov     ax,0dh          ;Enable
                out     70h,al          ;the unmasked
                in      al,21h          ;interrupts.
                and     al,0
                out     21h,al
;Restore the standard IRQ0 frequency 18,2/sec.
                mov     al,00110110b    ;Prepare channel 2 in 8259.
                out     43h,al
                mov     ax,0            ;For 18,2 quants in second.
                out     40h,al          ;Sending the low byte.
                xchg    al,ah           ;Taking the high byte.
                out     40h,al          ;Sending it.
                sti                     ;Enable all the interrupts.
                mov     ax,3
                int     10h             ;Clear screen.
                mov     ax,4c00h        ;Exit to DOS.
                int     21h
;---------------------------------------------------------------------
;               Three tasks for multi-tasking system.               --
;---------------------------------------------------------------------
;
; 1. The main_task check the "alarm" flag and reacts of the chanings.
;
main_task:
        assume cs:cseg,ds:dseg,ss:dseg,es:nothing
;  Initialization the new session of the game.
init:           cli
                mov     cur_level,2     ;The game begins from level 2.
                mov     cur_sublevel,3
                mov     alarm,0         ;Set all counts and flags to 0.
                mov     ball_count,0
;  Start the new level of the game.
start_game:     call    drawing_frame
                mov     closed_symbol,0b2h ;Preparing the Face.
                mov     face_position,0300h
                push    face_position
                call    coordinate
                pop     bx
                mov     byte ptr es:[bx],2h
                call    coord_init      ;Inizialize coordinates.
                call    write_level     ;Write current level and lives.
                call    init_ball       ;Balls inizialisation.
                mov     home_face,0     ;Clear face flag.
                mov     key,0           ;Clear key.
                mov     ball_count,0    ;Clear ball count.
                mov     al,cur_level    ;Define delay. How many balls?
                shl     al,1            ;To be exactly.
                mov     ah,32
                sub     ah,al
                mov     delay,ah        ;Define delay.
main_task1:     sti                     ;Enable interrupts.
                nop                     ;Waiting for changing
                nop                     ;of the "alarm" flag...
                cli                     ;By checking interrupts disabled.
                mov     al,alarm        ;Get alarm flag.
                test    al,al           ;Is it setted?
                jz      main_task1      ;No.
                test    al,1            ;Yes. Has a ball meeted a Face?
                jz      an1             ;No.
                call    back            ;Yes. Reaction.
                jmp     start_game      ;And from begin.
an1:            test    alarm,10b       ;The Face is at home?
                jnz     reaction        ;Yes!
                jmp     main_task1      ;No. Wait for the next alarm.
reaction:                               ;Reaction by Face's return to home.
;a)  Convert all the Traces to the frames.
                mov     home_face,0             ;Face is at home.
                mov     bx,640                  ;4th line.
                mov     cx,1680                 ;Checking 1680 positions.
r0:             cmp     byte ptr es:[bx],0feh   ;Is there a Trace?
                jne     r1                      ;No.
                mov     byte ptr es:[bx],0b2h   ;Else draw a frame element.
r1:             add     bx,2                    ;Next position.
                loop    r0                      ;Check it.
;b)   All is converted. Now we count the balls.
                mov     dl,30h                  ;The symbol to full.
r2:             mov     bx,640                  ;4th line.
                mov     cx,1680                 ;Search for the first space.
r3:             cmp     byte ptr es:[bx],20h    ;Found?
                je      r4                      ;Yes.
                add     bx,2                    ;No.
                loop    r3                      ;Searching...
                jmp     all_checked             ;No more spaces.
r4:             mov     byte ptr es:[bx],dl     ;Labeling the place.
                call    count_ball              ;Counting balls.
                inc     dl                      ;Change the symbol to full.
                jmp     r2                      ;Next field.
;c)   All is counted. What have we?
all_checked:    cmp     ball_count,1            ;All the balls diverced?
                je      next_level              ;Yes! The next level.
                mov     ball_count,0            ;Else clear ball count
                mov     bx,640                  ;and restore the screen.
                mov     cx,1680
r5:             cmp     byte ptr es:[bx],0b2h   ;Skip frame elements.
                je      r7
                cmp     byte ptr es:[bx],2h     ;Skip the Face.
                je      r7
                cmp     byte ptr es:[bx],7fh    ;Restore balls.
                jne     r6
                mov     byte ptr es:[bx],6fh    ;Restoring balls.
                jmp     r7
r6:             mov     byte ptr es:[bx],20h    ;Converting.
r7:             add     bx,2
                loop    r5
                mov     alarm,0         ;Clear alarm flag.
                mov     key,0           ;Clear key.
                jmp     main_task1      ;Nothing occurred.
next_level:     mov     cur_sublevel,3  ;To the next level.
                inc     cur_level       ;The next level.
                cmp     cur_level,13    ;The last level?
                je      hurra           ;Yes! End of the game.
                mov     alarm,0         ;Else clear alarm flag.
                jmp     start_game      ;To the game.
hurra:          mov     ah,attribut
                mov     al,20h          ;Game over.
                mov     cx,2000
                mov     di,0
                rep     stosw           ;Clear screen
                lea     si,ds:game_over ;Message.
                push    0a19h           ;Position for message.
                call    coordinate      ;Calculate coordinate in memory.
                pop     di              ;In di - position in video memory.
                mov     cx,18           ;18 symbols.
                mov     ah,1eh          ;Blinking attribut.
h1:             lodsb                   ;Load symbol.
                stosw                   ;Drawing it
                loop    h1              ;The next symbol.
                push    0f19h           ;Draw all.
                call    coordinate
                pop     di
                mov     cx,15
h2:             lodsb
                stosw
                loop    h2
                push    150bh
                call    coordinate
                pop     di
                mov     cx,44
                mov     ah,9fh
h3:             lodsb
                stosw
                loop    h3
                or      alarm,80h       ;Set flag to disable tasks 1 and 2.
h4:             sti                     ;Interrupts enabled.
                nop                     ;Waiting for the key...
                nop
                cli
                cmp     key,1           ;"Esc" pressed?
                jne     h5              ;No.
                jmp     exit            ;Yes. Exit out of the program.
h5:             cmp     key,1ch         ;"Enter" pressed?
                jne     h4              ;No. Waiting for the key...
                jmp     init            ;Yes. The new session of the game.
drawing_frame   proc    near
                mov     ah,attribut
                mov     al,20h          ;Attribut for crearing screen
                mov     cx,2000
                mov     di,0
                rep     stosw           ;Clear screen
                mov     al,0b2h         ;Symbol with attribute.
                mov     di,480          ;Third line.
                mov     cx,80           ;One columne.
                rep     stosw           ;Drawing.
                mov     cx,20           ;20 columnes on sides.
df1:            mov     word ptr es:[di],ax
                add     di,158
                mov     word ptr es:[di],ax
                add     di,2
                loop    df1
                mov     di,3840         ;Last line.
                mov     cx,80           ;One columne.
                rep     stosw           ;Drawing.
                lea     si,level        ;`Current level:`
                mov     cx,14           ;14 signs.
                mov     ah,attribut     ;Attribut.
                push    0203h           ;Row 2, column 3
                call    coordinate      ;Calculating position and
                pop     di              ;to di.
df2:            lodsb
                stosw                   ;Writing.
                loop    df2
                lea     si,sublevel     ;'Sublevel:'.
                mov     cx,9            ;9 signs.
                mov     ah,attribut     ;Attribut.
                push    0240h           ;Row 2, column 70
                call    coordinate      ;Calculating position and
                pop     di              ;to di.
df3:            lodsb
                stosw                   ;Writing.
                loop    df3
                ret
drawing_frame   endp
write_level     proc    near
;Simple writes the current play level and lives.
                push    ax dx di
                mov     al,cur_level
                mov     ah,0
                mov     dl,10
                div     dl
                mov     dx,ax           ;Save result.
                mov     ah,attribut
                mov     di,356
                add     al,30h          ;Convert to ASCII.
                stosw
                mov     al,dh
                add     al,30h
                stosw
                mov     al,cur_sublevel
                add     al,30h
                mov     di,474
                stosw
                pop     di dx ax
                ret
write_level     endp
back            proc    near                    ;Go back.
                cmp     cur_sublevel,1          ;Decrement of sublevel?
                je      b1                      ;No.
                dec     cur_sublevel            ;Yes.
                jmp     b2
b1:             cmp     cur_level,2             ;Decrement of level?
                je      b2                      ;No.
                dec     cur_level               ;Yes. Decrement of level
                mov     cur_sublevel,3          ;and set sublevel in 3.
b2:             mov     alarm,0                 ;Clear alarm flag,
                ret                             ;and return.
back            endp
coord_init      proc    near                    ;Balls' coordinates initialization.
                push    bx
                lea     bx,ball01               ;Initialize the first ball.
                mov     [bx.ball_coord],0502h
                mov     [bx.direction_row],0ffh
                mov     [bx.direction_col],1
                lea     bx,ball02               ;Initialize the second ball.
                mov     [bx.ball_coord],1120h
                mov     [bx.direction_row],1h
                mov     [bx.direction_col],0ffh
                lea     bx,ball03               ;Initialize the third ball.
                mov     [bx.ball_coord],1511h
                mov     [bx.direction_row],1h
                mov     [bx.direction_col],1h
                lea     bx,ball04               ;Initialize the 4th ball.
                mov     [bx.ball_coord],0520h
                mov     [bx.direction_row],0ffh
                mov     [bx.direction_col],0ffh
                lea     bx,ball05               ;Initialize the 5th ball.
                mov     [bx.ball_coord],0731h
                mov     [bx.direction_row],1h
                mov     [bx.direction_col],0ffh
                lea     bx,ball06               ;Initialize the 6th ball.
                mov     [bx.ball_coord],0a04h
                mov     [bx.direction_row],1h
                mov     [bx.direction_col],0ffh
                lea     bx,ball07               ;Initialize the 7th ball.
                mov     [bx.ball_coord],0f17h
                mov     [bx.direction_row],1h
                mov     [bx.direction_col],1h
                lea     bx,ball08               ;Initialize the 8th ball.
                mov     [bx.ball_coord],1002h
                mov     [bx.direction_row],0ffh
                mov     [bx.direction_col],0ffh
                lea     bx,ball09               ;Initialize the 9th ball.
                mov     [bx.ball_coord],1030h
                mov     [bx.direction_row],1h
                mov     [bx.direction_col],0ffh
                lea     bx,ball10               ;Initialize the 10th ball.
                mov     [bx.ball_coord],0540h
                mov     [bx.direction_row],1h
                mov     [bx.direction_col],0ffh
                lea     bx,ball11               ;Initialize the 11th ball.
                mov     [bx.ball_coord],100fh
                mov     [bx.direction_row],1h
                mov     [bx.direction_col],1h
                lea     bx,ball12               ;Initialize the last ball.
                mov     [bx.ball_coord],1227h
                mov     [bx.direction_row],0ffh
                mov     [bx.direction_col],0ffh
                pop     bx
                ret
coord_init      endp
init_ball       proc    near                    ;How many balls are there?
;Clear all the balls.
                push    bx cx
                mov     cx,12
                lea     bx,ball01
ib1:            mov     [bx.present_ball],0
                add     bx,5
                loop    ib1
;Set the balls.
                mov     cl,cur_level            ;Get the answer.
                mov     ch,0
                lea     bx,ball01
ib2:            mov     [bx.present_ball],1;Enable a ball.
                add     bx,5
                loop    ib2
                pop     cx bx
                ret
init_ball       endp
count_ball      proc    near
;The procedure to count balls in each frame. The highest result is writing
;to the variable ball_count. The symbol to paint is in dl, the beginning
;position is already labeled.
                push    ax bx cx dx di
                mov     ah,attribut
                push    ds
                push    es                      ;DS=ES
                pop     ds
                mov     bx,0                    ;Clear local ball count.
                mov     al,20h                  ;Find a space.
cb0:            mov     di,640
                mov     cx,1680
cb1:            repne   scasw                   ;Searching.
                jne     cb_exit                 ;No more spaces.
                dec     di
                dec     di                      ;Correcting di.
                cmp     byte ptr [di+2],dl      ;Is there symbol in layout?
                je      cb2                     ;Yes. Painting.
                cmp     byte ptr [di-2],dl      ;Is there symbol in layout?
                je      cb2                     ;Yes. Painting.
                cmp     byte ptr [di-160],dl    ;Is there symbol in layout?
                je      cb2                     ;Yes. Painting.
                cmp     byte ptr [di+160],dl    ;Is there symbol in layout?                je                              ;Yes.
                je      cb2                     ;Yes. Painting.
                cmp     byte ptr [di+158],dl    ;Is there symbol in layout?                je                              ;Yes.
                je      cb2                     ;Yes. Painting.
                cmp     byte ptr [di-158],dl    ;Is there symbol in layout?                je                              ;Yes.
                je      cb2                     ;Yes. Painting.
                cmp     byte ptr [di-162],dl    ;Is there symbol in layout?                je                              ;Yes.
                je      cb2                     ;Yes. Painting.
                cmp     byte ptr [di+162],dl    ;Is there symbol in layout?                je                              ;Yes.
                je      cb2                     ;Yes. Painting.
                jcxz    cb_exit                 ;No more spaces.
                inc     di                      ;Else search for next space.
                inc     di
                jmp     cb1
cb_exit:        pop     ds
                cmp     bx,0                    ;Have we found a ball?
                jnz     cb_exit0                ;Yes.
                mov     di,640
                mov     cx,1680
np0:            cmp     byte ptr es:[di],dl     ;Is the position labeled?
                jne     np1                     ;No. Next position.
                mov     byte ptr es:[di],0b2h   ;Yes. Now it ts a frame.
np1:            inc     di
                inc     di
                loop    np0
cb_exit0:       cmp     bx,ball_count           ;Have we more counted as
                jna     cb_exit1                ;we already have?
                mov     ball_count,bx           ;If so, store the new count.
cb_exit1:       pop     di dx cx bx ax
                ret
cb2:            mov     byte ptr [di],dl        ;Paint the new space.
                cmp     byte ptr [di+2],0b2h    ;A frame element?
                je      cb3                     ;Yes. Skip.
                cmp     byte ptr [di+2],2h      ;The Face?
                je      cb3                     ;Yes. Skip.
                cmp     byte ptr [di+2],7fh     ;It was a ball?
                je      cb3                     ;Yes. Skip.
                cmp     byte ptr [di+2],6fh     ;Ball?
                jne     cb2_1                   ;No.
                mov     byte ptr [di+2],7fh     ;Yes. Painting.
                inc     bx                      ;One ball more found.
                jmp     cb3
cb2_1:          mov     byte ptr [di+2],dl      ;Easy painting.
cb3:            cmp     byte ptr [di-2],0b2h    ;A frame element?
                je      cb4                     ;Yes. Skip.
                cmp     byte ptr [di-2],2h      ;The Face?
                je      cb4                     ;Yes. Skip.
                cmp     byte ptr [di-2],7fh     ;It was a ball?
                je      cb4                     ;Yes. Skip.
                cmp     byte ptr [di-2],6fh     ;Ball?
                jne     cb3_1                   ;No.
                mov     byte ptr [di-2],7fh     ;Yes. Painting.
                inc     bx                      ;One ball more found.
                jmp     cb4
cb3_1:          mov     byte ptr [di-2],dl      ;Easy painting.
cb4:            cmp     byte ptr [di-160],0b2h  ;A frame element?
                je      cb5                     ;Yes. Skip.
                cmp     byte ptr [di-160],2h    ;The Face?
                je      cb5                     ;Yes. Skip.
                cmp     byte ptr [di-160],7fh   ;It was a ball?
                je      cb5                     ;Yes. Skip.
                cmp     byte ptr [di-160],6fh   ;Ball?
                jne     cb4_1                   ;No.
                mov     byte ptr [di-160],7fh   ;Yes. Painting.
                inc     bx                      ;One ball more found.
                jmp     cb5
cb4_1:          mov     byte ptr [di-160],dl    ;Easy painting.
cb5:            cmp     byte ptr [di+160],0b2h  ;A frame element?
                je      cb6                     ;Yes. Skip.
                cmp     byte ptr [di+160],2h    ;The Face?
                je      cb6                     ;Yes. Skip.
                cmp     byte ptr [di+160],7fh   ;It was a ball?
                je      cb6                     ;Yes. Skip.
                cmp     byte ptr [di+160],6fh   ;Ball?
                jne     cb5_1                   ;No.
                mov     byte ptr [di+160],7fh   ;Yes. Painting.
                inc     bx                      ;One ball more found.
                jmp     cb6
cb5_1:          mov     byte ptr [di+160],dl    ;Easy painting.
cb6:            cmp     byte ptr [di+162],0b2h  ;A frame element?
                je      cb7                     ;Yes. Skip.
                cmp     byte ptr [di+162],2h    ;The Face?
                je      cb7                     ;Yes. Skip.
                cmp     byte ptr [di+162],7fh   ;It was a ball?
                je      cb7                     ;Yes. Skip.
                cmp     byte ptr [di+162],6fh   ;Ball?
                jne     cb6_1                   ;No.
                mov     byte ptr [di+162],7fh   ;Yes. Painting.
                inc     bx                      ;One ball more found.
                jmp     cb7
cb6_1:          mov     byte ptr [di+162],dl    ;Easy painting.
cb7:            cmp     byte ptr [di-162],0b2h  ;A frame element?
                je      cb8                     ;Yes. Skip.
                cmp     byte ptr [di-162],2h    ;The Face?
                je      cb8                     ;Yes. Skip.
                cmp     byte ptr [di-162],7fh   ;It was a ball?
                je      cb8                     ;Yes. Skip.
                cmp     byte ptr [di-162],6fh   ;Ball?
                jne     cb7_1                   ;No.
                mov     byte ptr [di-162],7fh   ;Yes. Painting.
                inc     bx                      ;One ball more found.
                jmp     cb8
cb7_1:          mov     byte ptr [di-162],dl    ;Easy painting.
cb8:            cmp     byte ptr [di-158],0b2h  ;A frame element?
                je      cb9                     ;Yes. Skip.
                cmp     byte ptr [di-158],2h    ;The Face?
                je      cb9                     ;Yes. Skip.
                cmp     byte ptr [di-158],7fh   ;It was a ball?
                je      cb9                     ;Yes. Skip.
                cmp     byte ptr [di-158],6fh   ;Ball?
                jne     cb8_1                   ;No.
                mov     byte ptr [di-158],7fh   ;Yes. Painting.
                inc     bx                      ;One ball more found.
                jmp     cb9
cb8_1:          mov     byte ptr [di-158],dl    ;Easy painting.
cb9:            cmp     byte ptr [di+158],0b2h  ;A frame element?
                je      cb10                    ;Yes. Skip.
                cmp     byte ptr [di+158],2h    ;The Face?
                je      cb10                    ;Yes. Skip.
                cmp     byte ptr [di+158],7fh   ;It was a ball?
                je      cb10                    ;Yes. Skip.
                cmp     byte ptr [di+158],6fh   ;Ball?
                jne     cb9_1                   ;No.
                mov     byte ptr [di+158],7fh   ;Yes. Painting.
                inc     bx                      ;One ball more found.
                jmp     cb10
cb9_1:          mov     byte ptr [di+158],dl    ;Easy painting.
cb10:           jmp     cb0                     ;The new space.
count_ball      endp
coordinate      proc    near
;Calculating a position in the video memory. Input: word row_column
;to the stack. Output: position in the video memory.
                enter   0,0
                push    ax dx
                mov     ax,[bp+4]               ;Get the input data.
                xchg    ah,al
                mov     ah,0
                mov     dl,80                   ;80 columnes in a row.
                mul     dl
                mov     dx,[bp+4]
                mov     dh,0
                add     ax,dx                   ;Plus column-number.
                shl     ax,1                    ;Video attribute.
                mov     [bp+4],ax               ;Output to the stack.
                pop     dx ax
                leave
                ret
coordinate      endp
;
; 2. The task1 moves all the initialized balls.
;
task1:          sti
                test    alarm,80h               ;Task disabled?
                jnz     task1                   ;Yes. Exit.
                lea     bx,ball01               ;No. Moving all the balls.
                call    move_ball
                lea     bx,ball02
                call    move_ball
                lea     bx,ball03
                call    move_ball
                lea     bx,ball04
                call    move_ball
                lea     bx,ball05
                call    move_ball
                lea     bx,ball06
                call    move_ball
                lea     bx,ball07
                call    move_ball
                lea     bx,ball08
                call    move_ball
                lea     bx,ball09
                call    move_ball
                lea     bx,ball10
                call    move_ball
                lea     bx,ball11
                call    move_ball
                lea     bx,ball12
                call    move_ball
                jmp     task1
move_ball       proc    near
                test    alarm,80h               ;Task disabled?
                jz      mbb                     ;No. We can begin.
                ret                             ;Yes. Exit.
mbb:            push    ax cx dx di
                test    [bx.present_ball],1      ;Is the ball present?
                jnz     mb0                      ;Yes.
                jmp     move_ball_exit           ;No. Exit.
mb0:            mov     ax,[bx.ball_coord]       ;Take current coordinate,
                mov     dh,[bx.direction_row]    ;direction
                mov     dl,[bx.direction_col]    ;and
                add     ah,dh                    ;calculate a new coordinate.
                add     al,dl                    ;But do not save it.
                push    ax
                call    coordinate1
                pop     di
                cmp     byte ptr es:[di],0feh    ;Check only, if a ball has
                je      ball_alarm               ;meeted Trace
                cmp     byte ptr es:[di],02h     ;or the Face.
                jne     mb00                     ;If so,
                test    home_face,1              ;and the Face isn't at home,
                jnz     ball_alarm               ;set alarm flag end exit.
mb00:           mov     cx,0                    ;Clear cx - changing flag.
                push    bx                      ;Save the structure adress.
                push    [bx.ball_coord]         ;Take the coordinate.
                call    coordinate1             ;Calculate position in the
                pop     bx                      ;video memory.
                pop     di                      ;Restore structure adress.
                cmp     byte ptr es:[bx-2],0b2h  ;Is the border left?
                jne     mb1                      ;No.
l001:           mov     [di.direction_col],1     ;Else change direction,
                or      cx,1                     ;set changing flag
                jmp     check_right              ;and check right side.
mb1:            cmp     byte ptr es:[bx-2],2h    ;Or the Face?
                jne     l100                     ;No.
                test    home_face,1              ;Yes.But is it at home?
                jnz     ball_alarm               ;No!
                jmp     l001                     ;Yes. As well as border.
l100:           cmp     byte ptr es:[bx-2],0feh  ;Or a Trace?
                je      ball_alarm
check_right:    cmp     byte ptr es:[bx+2],0b2h  ;Is the border right?
                jne     mb2                      ;No.
l002:           mov     [di.direction_col],0ffh  ;Else change direction,
                or      cx,1                     ;set changing flag,
                jmp     check_down               ;and check down
mb2:            cmp     byte ptr es:[bx+2],2h    ;Or the Face?
                jne     l101                     ;No.
                test    home_face,1              ;Yes.But is it at home?
                jnz     ball_alarm               ;No!
                jmp     l002                     ;Yes. As well as border.
ball_alarm:     mov     alarm,1                  ;****Exit point *****¿
                jmp     move_ball_exit           ;****when alarm.*****Ù
l101:           cmp     byte ptr es:[bx+2],0feh  ;Or a Trace?
                je      ball_alarm
check_down:     cmp     byte ptr es:[bx+160],0b2h;Is the border down?
                jne     mb3                      ;No.
l003:           mov     [di.direction_row],0ffh  ;Else change direction,
                or      cx,1                     ;set changing flag,
                jmp     check_up                 ;and check up.
mb3:            cmp     byte ptr es:[bx+160],2h  ;Or the Face?
                jne     l102                     ;No.
                test    home_face,1              ;Yes.But is it at home?
                jnz     ball_alarm               ;No!
                jmp     l003                     ;Yes. As well as border.
l102:           cmp     byte ptr es:[bx+160],0feh;Or a Trace?
                je      ball_alarm
check_up:       cmp     byte ptr es:[bx-160],0b2h;Is the border up?
                jne     mb4                      ;No.
l004:           mov     [di.direction_row],1     ;Else change direction,
                or      cx,1                     ;changing flag,
                jmp     ac                       ;and check corners.
mb4:            cmp     byte ptr es:[bx-160],2h  ;Or the Face?
                jne     l103                     ;No.
                test    home_face,1              ;Yes.But is it at home?
                jnz     ball_alarm               ;No!
                jmp     l004                     ;Yes. As well as border.
l103:           cmp     byte ptr es:[bx-160],0feh;Or a Trace?
                je      ball_alarm
ac:             test    cx,1                     ;Took change place?
                jnz     mb8                      ;When changed - exit.
                cmp     byte ptr es:[bx+162],20h ;Is a corner right down?
                je      mb5                      ;No.
                cmp     byte ptr es:[bx+162],6fh ;Is a ball right down?
                je      mb5                      ;No.
                mov     [di.direction_row],0ffh  ;Else inverse direction
                mov     [di.direction_col],0ffh
                jmp     mb8                      ;and exit.
mb5:            cmp     byte ptr es:[bx+158],20h ;Is a corner left down?
                je      mb6                      ;No.
                cmp     byte ptr es:[bx+158],6fh ;Is a ball left down?
                je      mb6                      ;No.
                mov     [di.direction_row],0ffh  ;Else inverse direction
                mov     [di.direction_col],1
                jmp     mb8                      ;and exit.
mb6:            cmp     byte ptr es:[bx-162],20h ;Is a corner left up?
                je      mb7                      ;No.
                cmp     byte ptr es:[bx-162],6fh ;Is a ball left up?
                je      mb7                      ;No.
                mov     [di.direction_row],1     ;Else inverse direction
                mov     [di.direction_col],1
                jmp     mb8                      ;and exit.
mb7:            cmp     byte ptr es:[bx-158],20h ;Is a corner right up?
                je      mb8                      ;No.
                cmp     byte ptr es:[bx-158],6fh ;Is a ball right up?
                je      mb8                      ;No.
                mov     [di.direction_row],1     ;Else inverse direction
                mov     [di.direction_col],0ffh
mb8:            mov     ah,attribut
                mov     al,20h                   ;Erase the ball.
                mov     es:[bx],ax
                mov     ax,[di.ball_coord]       ;Take current coordinate,
                mov     dh,[di.direction_row]    ;direction
                mov     dl,[di.direction_col]    ;and
                add     ah,dh                    ;calculate a new coordinate.
                add     al,dl
                push    ax
                mov     [di.ball_coord],ax       ;Store it.
                call    coordinate1              ;Calculate video position.
                pop     bx              ;Get it.
                mov     ah,attribut     ;Now
                mov     al,6fh          ;drawing a ball.
                mov     es:[bx],ax
                cli                     ;Delay.
                mov     clock,0         ;Set clock in 0.
mb9:            sti                     ;Wait.
                nop
                nop
                nop
                nop
                nop
                nop
                cli
                mov     al,clock        ;Read the clock.
                cmp     al,delay        ;Have we enough waited?
                jb      mb9             ;No. Waiting...
move_ball_exit: pop     di dx cx ax
                ret
move_ball       endp
coordinate1     proc    near
;Calculating a position in the video memory. Input: word row_column
;to the stack. Output: position in the video memory.
                enter   0,0
                push    ax dx
                mov     ax,[bp+4]       ;Get the input data.
                xchg    ah,al
                mov     ah,0
                mov     dl,80           ;80 columnes in a row.
                mul     dl
                mov     dx,[bp+4]
                mov     dh,0
                add     ax,dx           ;Plus column-number.
                shl     ax,1            ;Video attribut.
                mov     [bp+4],ax       ;Output to the stack
                pop     dx ax
                leave
                ret
coordinate1     endp
;
; 3. The task2 moves the Face.
;
task2:          sti
                test    alarm,80h
                jnz     task2
                mov     al,0            ;0 - the code was readed.
                cli                     ;We will read the scan code.
                xchg    key,al          ;Get the code.
                sti
                cmp     al,1            ;Is it Esc?
                jne     read_key1       ;No.
                jmp     exit            ;Yes. Exit
read_key1:      sti
                cmp     al,48h          ;Move the Face up?
                jne     read_key2       ;No.
                call    move_up         ;Yes. Moving up.
                jmp     task2           ;Forward.
read_key2:      sti
                cmp     al,50h          ;Move the Face down?
                jne     read_key3       ;No.
                call    move_down       ;Yes. Moving down.
                jmp     task2           ;Forward.
read_key3:      sti
                cmp     al,4bh          ;Move the Face left?
                jne     read_key4       ;No.
                call    move_left       ;Yes. Moving left.
                jmp     task2           ;Forward.
read_key4:      sti
                cmp     al,4dh          ;Move the Face right?
                jne     task2           ;No. There is no command.
                call    move_right      ;Yes. Moving right.
                jmp     task2
move_up         proc    near            ;Moves the Face up.
                sti
                push    ax bx dx
                mov     ax,face_position;Take current face's position.
                cmp     ah,03h          ;Can the face up?
                jna     no_up           ;No. It cannot.
                mov     dh,closed_symbol;Take the closed symbol.
                cmp     dh,20h          ;Is a space closed?
                jne     m1              ;No.
                mov     dh,0feh         ;Write Trace
m1:             push    ax
                call    coordinate2
                pop     bx              ;In bx - video position.
                mov     byte ptr es:[bx],dh
                dec     ah              ;The next row up.
                mov     face_position,ax;Store it.
                push    ax
                call    coordinate2     ;The new screen position.
                pop     bx
                mov     dl,byte ptr es:[bx];New closed symbol.
                mov     closed_symbol,dl;Store it.
                mov     byte ptr es:[bx],2h;Drawing the Face.
                cmp     dx,0b2b2h       ;Was the Face at home?
                je      no_up           ;Yes.
                or      home_face,1     ;Else set home flag.
                cmp     dl,0b2h         ;Is the Face at home?
                jne     no_up           ;No.
                mov     alarm,2         ;Yes. The Face has returned!
no_up:          pop     dx bx ax
                ret
move_up         endp
move_down       proc    near            ;Moves the Face down.
                sti
                push    ax bx dx
                mov     ax,face_position;Take current face's position.
                cmp     ah,24           ;Can the face down?
                je      no_down         ;No. It cannot.
                mov     dh,closed_symbol;Take the closed symbol.
                cmp     dh,20h          ;Is a space closed?
                jne     m2              ;No.
                mov     dh,0feh         ;Write Trace
m2:             push    ax
                call    coordinate2
                pop     bx              ;In bx - video position.
                mov     byte ptr es:[bx],dh
                inc     ah              ;The next row down.
                mov     face_position,ax;Store it.
                push    ax
                call    coordinate2     ;The new screen position.
                pop     bx
                mov     dl,byte ptr es:[bx];New closed symbol.
                mov     closed_symbol,dl;Store it.
                mov     byte ptr es:[bx],2h;Drawing the Face.
                cmp     dx,0b2b2h       ;Is the Face at home?
                je      no_down         ;Yes.
                or      home_face,1     ;Else set home flag.
                cmp     dl,0b2h         ;Is the Face at home?
                jne     no_down         ;No.
                mov     alarm,2         ;Yes. The Face has returned!
no_down:        pop     dx bx ax
                ret
move_down       endp
move_left       proc    near            ;Moves the Face left.
                sti
                push    ax bx dx
                mov     ax,face_position;Take current face's position.
                cmp     al,0            ;Can the Face left?
                je      no_left         ;No. It cannot.
                mov     dh,closed_symbol;Take the closed symbol.
                cmp     dh,20h          ;Is a space closed?
                jne     m3              ;No.
                mov     dh,0feh         ;Write Trace
m3:             push    ax
                call    coordinate2
                pop     bx              ;In bx - video position.
                mov     byte ptr es:[bx],dh
                dec     al              ;The next column left.
                mov     face_position,ax;Store it.
                push    ax
                call    coordinate2     ;The new screen position.
                pop     bx
                mov     dl,byte ptr es:[bx];New closed symbol.
                mov     closed_symbol,dl;Store it.
                mov     byte ptr es:[bx],2h;Drawing the Face.
                cmp     dx,0b2b2h       ;Is the Face at home?
                je      no_left         ;Yes.
                or      home_face,1     ;Else set home flag.
                cmp     dl,0b2h         ;Is the Face at home?
                jne     no_left         ;No.
                mov     alarm,2         ;Yes. The Face has returned!
no_left:        pop     dx bx ax
                ret
move_left       endp
move_right      proc    near            ;Moves the Face right.
                sti
                push    ax bx dx
                mov     ax,face_position;Take current face's position.
                cmp     al,79           ;Can the Face right?
                je      no_right        ;No. It cannot.
                mov     dh,closed_symbol;Take the closed symbol.
                cmp     dh,20h          ;Is a space closed?
                jne     m4              ;No.
                mov     dh,0feh         ;Write Trace
m4:             push    ax
                call    coordinate2
                pop     bx              ;In bx - video position.
                mov     byte ptr es:[bx],dh
                inc     al              ;The next column right.
                mov     face_position,ax;Store it.
                push    ax
                call    coordinate2     ;The new screen position.
                pop     bx
                mov     dl,byte ptr es:[bx];New closed symbol.
                mov     closed_symbol,dl;Store it.
                mov     byte ptr es:[bx],2h;Drawing the Face.
                cmp     dx,0b2b2h       ;Is the Face at home?
                je      no_right        ;Yes.
                or      home_face,1     ;Else set home flag.
                cmp     dl,0b2h         ;Is the Face at home?
                jne     no_right        ;No.
                mov     alarm,2         ;Yes. The Face has returned!
no_right:       pop     dx bx ax
                ret
move_right      endp
coordinate2     proc    near
;Calculating a position in the video memory. Input: word row_column
;to the stack. Output: position in the video memory.
                sti
                enter   0,0
                push    ax dx
                mov     ax,[bp+4]       ;Get the input data.
                xchg    ah,al
                mov     ah,0
                mov     dl,80           ;80 columnes in a row.
                mul     dl
                mov     dx,[bp+4]
                mov     dh,0
                add     ax,dx           ;Plus column-number.
                shl     ax,1            ;Video attribut.
                mov     [bp+4],ax       ;Output to the stack
                pop     dx ax
                leave
                ret
coordinate2     endp

;
;I n t e r r u p t s.
;
;Hardware interrupts irq2...irq7
        assume cs:cseg,ds:dseg
dummy_iret0:    push    ax              ;Simply send the sign of interrupt's
                mov     al,20h          ;end to the interrupts controller.
                out     20h,al
                pop     ax
                iret
dummy_iret1:    push    ax              ;Simply send the sign of interrupt's
                mov     al,20h          ;end to the interrupts controllers.
                out     20h,al
                out     0a0h,al
                pop     ax
                iret
;Timer hardware interrupt.
timer:          inc     clock
                push    ax              ;Simply send the sign of interrupt's
                mov     al,20h          ;end to the interrupts controller.
                out     20h,al
                str     ax              ;Get current task selector.
                add     ax,8h           ;Get the next task selector.
                cmp     ax,58h
                jb      timer1
                mov     ax,40h
timer1:         mov     ds:next_selector,ax
                pop     ax
                jmp     dword ptr ds:next_task
                iret
;Keyboard interrupt.
keyboard:       push    ax              ;Store ax
                in      al,60h          ;Read the scan-code.
                mov     key,al          ;Store it.
                in      al,61h          ;End
                mov     ah,al           ;of
                or      al,80h          ;new
                out     61h,al          ;keyboard interrupt.
                xchg    ah,al
                out     61h,al
                mov     al,20h
                out     20h,al
                pop     ax              ;Restore ax.
                iret                    ;End.
start           endp
cseg_size=$-cseg
cseg            ends
                end     start

