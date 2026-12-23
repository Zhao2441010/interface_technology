; Car turn signal demo using the supplied 8086 and 8255 circuit.
; K0 on PB0 requests the left signal. K1 on PB1 requests the right signal.
; Switch inputs and LEDs are active low on the supplied board.

CODES SEGMENT
    ASSUME CS:CODES

START:
    ; Port A output, Port B input.
    MOV DX, 206H
    MOV AL, 82H
    OUT DX, AL

    ; Turn every active-low LED off before reading the switches.
    MOV DX, 200H
    MOV AL, 0FFH
    OUT DX, AL

READ_SWITCHES:
    ; K0 is PB0 and K1 is PB1. A pressed switch reads as zero.
    MOV DX, 202H
    IN AL, DX
    AND AL, 03H

    CMP AL, 02H         ; K0 pressed, K1 released.
    JE LEFT_SIGNAL

    CMP AL, 01H         ; K0 released, K1 pressed.
    JE RIGHT_SIGNAL

    CMP AL, 00H         ; Both switches pressed.
    JE HAZARD_SIGNAL

    ; Neither switch is on.
    MOV DX, 200H
    MOV AL, 0FFH
    OUT DX, AL
    JMP READ_SWITCHES

LEFT_SIGNAL:
    ; L7 and L6 on. Active-low output.
    MOV DX, 200H
    MOV AL, 03FH
    OUT DX, AL
    CALL DELAY
    MOV AL, 0FFH
    OUT DX, AL
    CALL DELAY
    JMP READ_SWITCHES

RIGHT_SIGNAL:
    ; L1 and L0 on. Active-low output.
    MOV DX, 200H
    MOV AL, 0FCH
    OUT DX, AL
    CALL DELAY
    MOV AL, 0FFH
    OUT DX, AL
    CALL DELAY
    JMP READ_SWITCHES

HAZARD_SIGNAL:
    ; Both ends on together. Active-low output.
    MOV DX, 200H
    MOV AL, 03CH
    OUT DX, AL
    CALL DELAY
    MOV AL, 0FFH
    OUT DX, AL
    CALL DELAY
    JMP READ_SWITCHES

DELAY PROC NEAR
    PUSH BX
    PUSH CX
    MOV BL, 120
DELAY_OUTER:
    MOV CX, 1500
DELAY_INNER:
    NOP
    NOP
    LOOP DELAY_INNER
    DEC BL
    JNZ DELAY_OUTER
    POP CX
    POP BX
    RET
DELAY ENDP

CODES ENDS
    END START




