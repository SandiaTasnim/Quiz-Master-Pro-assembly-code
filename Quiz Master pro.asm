include "emu8086.inc"


.MODEL SMALL 

.STACK 100H

;;;------ MACROS -------

NEWLINE_MACRO MACRO
    
    MOV DL, 10
    MOV AH, 02h
    INT 21h
    
    
    MOV DL, 13
    MOV AH, 02h
    INT 21h   
    
ENDM  


PRINT_PROMPT MACRO msg
    
    LEA DX, msg
    MOV AH, 9
    INT 21H
    
ENDM 

PRINT_REG9 MACRO reg 
    MOV DX, reg
    MOV AH, 9
    INT 21H

ENDM

PRINT_REG2 MACRO reg 
    MOV DL, reg
    MOV AH,  2
    INT 21H
ENDM





.DATA
    ; System messages
    WELCOME_MSG     DB 'Welcome to Quiz Master 8086!$'
    LOGIN_PROMPT    DB 0AH,0DH,'Login System',0AH,0DH,'------------',0AH,0DH,'$'
    FIRST_PLAYER    DB 'PLAYER 1$' 
    SECOND_PLAYER   DB 'PLAYER 2$'
    USERNAME_PROMPT DB 0AH,0DH,'Enter username: $'
    PASS_PROMPT     DB 0AH,0DH,'Enter password: $'
    LOGIN_SUCCESS   DB 0AH,0DH,'Login successful!$'
    LOGIN_FAIL      DB 0AH,0DH,'Invalid credentials! Try again.$'
    PRESS_KEY       DB 0AH,0DH,'Press any key to continue...$'
    GAMEOVER_MSG    DB 0AH,0DH,'Game Over! Thanks for playing!$'
    P_MSG           DB 'Player $' 
    L_MSG           DB 'Level $'

    
    
    
    ; Q&A , game messages
    ANSWER_PROMPT   DB 0AH,0DH,'Enter Answer (A/B/C/D): $' 
    CORRECT_MSG     DB 0AH,0DH,'Correct answer!$'
    WRONG_MSG       DB 0AH,0DH,'Wrong answer!$'
    LIFELINE_MSG    DB 0AH,0DH,'Lifeline used! Two incorrect options removed.$'
    LIFELINE_MSG2   DB 0AH,0DH,'Lifeline left: $'
    LIFELINE_HINT   DB 0AH,0DH,'Want to use lifeline(50:50)? (0/1): $'  
    SCORE_MSG       DB 0AH,0DH,'Your score: $'
    NEXT_PLAYER_MSG DB 0AH,0DH,'Next players turn!$'
    WINNER_MSG      DB 0AH,0DH,'Winner of the game: $'
    INVALID_MSG     DB 0AH,0DH,'Invalid Choice $' 
    NEXTLEVEL_MSG   DB 0AH,0DH,'Advancing to next level: $'
    
    
    ; Authentication data
    USER1           DB 'player1',0      ; Null-terminated strings for comparison
    USER1_LEN       EQU $ - USER1
    PASS1           DB 'pass1',0
    PASS1_LEN       EQU $ - PASS1
    
    USER2           DB 'player2',0
    USER2_LEN       EQU $ - USER2
    PASS2           DB 'pass2',0
    PASS2_LEN       EQU $ - PASS2
    
    USER_BUFFER     DB 20 DUP(0)
    PASS_BUFFER     DB 20 DUP(0)
    
    ; Menu options
    MENU_TITLE      DB 0AH,0DH,'QUIZ MASTER 8086 - MAIN MENU',0AH,0DH,'---------------------------',0AH,0DH,'$'
    MENU_OPT1       DB '1. Start Game',0AH,0DH,'$'
    MENU_OPT2       DB '2. Instructions',0AH,0DH,'$'
    MENU_OPT3       DB '3. Exit Game',0AH,0DH,'$'
    MENU_PROMPT     DB 0AH,0DH,'Select an option (1-3): $'
    
    INSTRUCTIONS    DB 0AH,0DH,'INSTRUCTIONS:',0AH,0DH
                    DB '- This is a multiplayer quiz game',0AH,0DH
                    DB '- Each player takes turns answering questions',0AH,0DH
                    DB '- Each player has 3 lifelines',0AH,0DH
                    DB '- A lifeline removes 2 wrong options',0AH,0DH
                    DB '- There are 10 levels of increasing difficulty',0AH,0DH
                    DB '- The player with the highest score wins!$'
    
    ; Game state variables
    CURRENT_PLAYER   DB 1 ; 1 or 2
    PLAYER1_SCORE    DB 0
    PLAYER2_SCORE    DB 0
    PLAYER1_LIFELINE DB 3
    PLAYER2_LIFELINE DB 3
    CURRENT_LEVEL    DB 1
    DEFAULT_LIFELINE DB 2 
    
    LIFELINE_ACTIVE  DB 0 
    ; 0/1 (1 means ACTIVE) -> handle both users lifeline mode 
    ; need to toggle it carefully
    
    CURRENT_QUES_NUM DB 1;   
    
    
    
    ; Questions and answers data
    ; Format: Question, Option A, Option B, Option C, Option D, Correct option (1-4)
    Q1_TEXT         DB 'What is the capital of France?$'
    Q1_OPT_A        DB 'A. London$'
    Q1_OPT_B        DB 'B. Paris$'
    Q1_OPT_C        DB 'C. Berlin$'
    Q1_OPT_D        DB 'D. Madrid$'
    Q1_ANSWER       DB 2         ; B is correct
    
    Q2_TEXT         DB 'Which planet is known as the Red Planet?$'
    Q2_OPT_A        DB 'A. Venus$'
    Q2_OPT_B        DB 'B. Jupiter$'
    Q2_OPT_C        DB 'C. Mars$'
    Q2_OPT_D        DB 'D. Saturn$'
    Q2_ANSWER       DB 3         ; C is correct
    
    Q3_TEXT         DB 'What is the largest mammal?$'
    Q3_OPT_A        DB 'A. Elephant$'
    Q3_OPT_B        DB 'B. Blue Whale$'
    Q3_OPT_C        DB 'C. Giraffe$'
    Q3_OPT_D        DB 'D. Rhinoceros$'
    Q3_ANSWER       DB 2         ; B is correct
    
    Q4_TEXT         DB 'Who painted the Mona Lisa?$'
    Q4_OPT_A        DB 'A. Vincent van Gogh$'
    Q4_OPT_B        DB 'B. Pablo Picasso$'
    Q4_OPT_C        DB 'C. Leonardo da Vinci$'
    Q4_OPT_D        DB 'D. Michelangelo$'
    Q4_ANSWER       DB 3         ; C is correct
    
    Q5_TEXT         DB 'What is the chemical formula for water?$'
    Q5_OPT_A        DB 'A. H2O$'
    Q5_OPT_B        DB 'B. CO2$'
    Q5_OPT_C        DB 'C. O2$'
    Q5_OPT_D        DB 'D. H2SO4$'
    Q5_ANSWER       DB 1         ; A is correct
    
    Q6_TEXT         DB 'What is the largest organ in the human body?$'
    Q6_OPT_A        DB 'A. Heart$'
    Q6_OPT_B        DB 'B. Liver$'
    Q6_OPT_C        DB 'C. Brain$'
    Q6_OPT_D        DB 'D. Skin$'
    Q6_ANSWER       DB 4         ; D is correct
    
    Q7_TEXT         DB 'Which element has the chemical symbol Fe?$'
    Q7_OPT_A        DB 'A. Iron$'
    Q7_OPT_B        DB 'B. Gold$'
    Q7_OPT_C        DB 'C. Silver$'
    Q7_OPT_D        DB 'D. Fluorine$'
    Q7_ANSWER       DB 1         ; A is correct
    
    Q8_TEXT         DB 'Which programming language was created first?$'
    Q8_OPT_A        DB 'A. Java$'
    Q8_OPT_B        DB 'B. Python$'
    Q8_OPT_C        DB 'C. FORTRAN$'
    Q8_OPT_D        DB 'D. C++$'
    Q8_ANSWER       DB 3         ; C is correct
    

    
    ; Question addresses table (for indirect access)
    Q_TABLE         DW OFFSET Q1_TEXT, OFFSET Q1_OPT_A, OFFSET Q1_OPT_B, OFFSET Q1_OPT_C, OFFSET Q1_OPT_D, OFFSET Q1_ANSWER
                    DW OFFSET Q2_TEXT, OFFSET Q2_OPT_A, OFFSET Q2_OPT_B, OFFSET Q2_OPT_C, OFFSET Q2_OPT_D, OFFSET Q2_ANSWER
                    DW OFFSET Q3_TEXT, OFFSET Q3_OPT_A, OFFSET Q3_OPT_B, OFFSET Q3_OPT_C, OFFSET Q3_OPT_D, OFFSET Q3_ANSWER
                    DW OFFSET Q4_TEXT, OFFSET Q4_OPT_A, OFFSET Q4_OPT_B, OFFSET Q4_OPT_C, OFFSET Q4_OPT_D, OFFSET Q4_ANSWER
                    DW OFFSET Q5_TEXT, OFFSET Q5_OPT_A, OFFSET Q5_OPT_B, OFFSET Q5_OPT_C, OFFSET Q5_OPT_D, OFFSET Q5_ANSWER
                    DW OFFSET Q6_TEXT, OFFSET Q6_OPT_A, OFFSET Q6_OPT_B, OFFSET Q6_OPT_C, OFFSET Q6_OPT_D, OFFSET Q6_ANSWER
                    DW OFFSET Q7_TEXT, OFFSET Q7_OPT_A, OFFSET Q7_OPT_B, OFFSET Q7_OPT_C, OFFSET Q7_OPT_D, OFFSET Q7_ANSWER
                    DW OFFSET Q8_TEXT, OFFSET Q8_OPT_A, OFFSET Q8_OPT_B, OFFSET Q8_OPT_C, OFFSET Q8_OPT_D, OFFSET Q8_ANSWER
                   
    
    TEMP            DB ?         ; Temporary variable
    OPTION_HIDE     DB 4 DUP(0)  ; Used for lifeline (0=show, 1=hide)
    USER_CHOICE     DB ?         ; Store user's answer

.CODE    


MAIN PROC
    ; Initialize DS
    MOV AX, @DATA
    MOV DS, AX
    
    ; Display welcome message
    LEA DX, WELCOME_MSG
    MOV AH, 9
    INT 21H
    
    ; Authentication system
    ;CALL AUTHENTICATE
    
    ; Main menu
    MENU_LOOP:
        CALL CLEAR_SCREEN
        CALL DISPLAY_MENU
        
        ; Get menu choice
        MOV AH, 1
        INT 21H
        SUB AL, '0'  ; Convert from ASCII
        
        CMP AL, 1
        JE START_GAME
        CMP AL, 2
        JE SHOW_INSTRUCTIONS
        CMP AL, 3
        JE EXIT_GAME
        
        JMP MENU_LOOP ; Invalid choice, show menu again
        
    START_GAME:
        CALL PLAY_GAME
        JMP MENU_LOOP
        
    SHOW_INSTRUCTIONS:
        CALL DISPLAY_INSTRUCTIONS
        JMP MENU_LOOP
        
    EXIT_GAME:
        ; Display exit message
        PRINT_PROMPT GAMEOVER_MSG

        
        ; Exit to DOS
        MOV AX, 4C00H
        INT 21H
MAIN ENDP 



; newline proc

NEWLINE PROC
    MOV AH,2
    MOV DL,10
    INT 21h 
    mov ah, 2
    MOV DL,13
    INT 21h 
    
    RET
NEWLINE ENDP



; Authentication procedure
AUTHENTICATE PROC
    ; Player 1 authentication
    CALL CLEAR_SCREEN
    
    ; Display login prompt
    PRINT_PROMPT LOGIN_PROMPT
    
    PRINT_PROMPT FIRST_PLAYER
    
    CALL NEWLINE
    
    AUTH_RETRY_P1:
        ; Get username
        PRINT_PROMPT USERNAME_PROMPT
        
        
        LEA SI, USER_BUFFER
        CALL GET_STRING
        
        ; Get password
        PRINT_PROMPT PASS_PROMPT
        
        
        LEA SI, PASS_BUFFER
        CALL GET_STRING
        
        ; Check Player 1 credentials
        LEA SI, USER_BUFFER
        LEA DI, USER1
        CALL COMPARE_STRINGS
        CMP AL, 1
        JNE AUTH_FAIL_P1
        
        LEA SI, PASS_BUFFER
        LEA DI, PASS1
        CALL COMPARE_STRINGS
        CMP AL, 1
        JE AUTH_SUCCESS_P1
        
    AUTH_FAIL_P1:
        ; Login failed
        PRINT_PROMPT LOGIN_FAIL
        
        ; Wait for key press
        PRINT_PROMPT PRESS_KEY
        
        MOV AH, 1
        INT 21H
        
        JMP AUTH_RETRY_P1
        
    AUTH_SUCCESS_P1:
        PRINT_PROMPT LOGIN_SUCCESS
        
    
    ; Player 2 authentication
    PRINT_PROMPT PRESS_KEY

    MOV AH, 1
    INT 21H
    
    CALL CLEAR_SCREEN
    
    ; Display login prompt for Player 2
    PRINT_PROMPT LOGIN_PROMPT

    
    PRINT_PROMPT SECOND_PLAYER
     
    CALL NEWLINE
    
    AUTH_RETRY_P2:
        ; Get username
        PRINT_PROMPT USERNAME_PROMPT

        
        LEA SI, USER_BUFFER
        CALL GET_STRING
        
        ; Get password
        PRINT_PROMPT PASS_PROMPT
       
        
        LEA SI, PASS_BUFFER
        CALL GET_STRING
        
        ; Check Player 2 credentials
        LEA SI, USER_BUFFER
        LEA DI, USER2
        CALL COMPARE_STRINGS
        CMP AL, 1
        JNE AUTH_FAIL_P2
        
        LEA SI, PASS_BUFFER
        LEA DI, PASS2
        CALL COMPARE_STRINGS
        CMP AL, 1
        JE AUTH_SUCCESS_P2
        
    AUTH_FAIL_P2:
        ; Login failed
        PRINT_PROMPT LOGIN_FAIL

        
        ; Wait for key press
        PRINT_PROMPT PRESS_KEY
        
        MOV AH, 1
        INT 21H
        
        JMP AUTH_RETRY_P2
        
    AUTH_SUCCESS_P2:
        PRINT_PROMPT LOGIN_SUCCESS
        
        ; Wait for key press
        PRINT_PROMPT PRESS_KEY
        
        MOV AH, 1
        INT 21H
        
        RET
AUTHENTICATE ENDP



; Get string from user input  

GET_STRING PROC  
    
    MOV CX, 0  ; Character counter
    
    INPUT_LOOP:
        MOV AH, 1
        INT 21H
        
        CMP AL, 0DH  ; Check for Enter key
        JE END_INPUT
        
        MOV [SI], AL  ; Store character
        INC SI
        INC CX
        CMP CX, 19    ; Maximum 19 chars + null terminator
        JL INPUT_LOOP
        
    END_INPUT:
        MOV BYTE PTR [SI], 0  ; Null terminate the string
        RET
GET_STRING ENDP



; Check user credentials
CHECK_CREDENTIALS PROC
    ; Try User1
    LEA SI, USER_BUFFER
    LEA DI, USER1
    CALL COMPARE_STRINGS
    CMP AL, 1
    JNE TRY_USER2
    
    LEA SI, PASS_BUFFER
    LEA DI, PASS1
    CALL COMPARE_STRINGS
    CMP AL, 1
    JE VALID_CREDS
    
    TRY_USER2:
    LEA SI, USER_BUFFER
    LEA DI, USER2
    CALL COMPARE_STRINGS
    CMP AL, 1
    JNE INVALID_CREDS
    
    LEA SI, PASS_BUFFER
    LEA DI, PASS2
    CALL COMPARE_STRINGS
    CMP AL, 1
    JE VALID_CREDS
    
    INVALID_CREDS:
    MOV AL, 0
    RET
    
    VALID_CREDS:
    MOV AL, 1
    RET
CHECK_CREDENTIALS ENDP

; Compare two null-terminated strings
COMPARE_STRINGS PROC
    PUSH CX
    PUSH SI
    PUSH DI
    
    CMP_LOOP:
        MOV AL, [SI]
        MOV BL, [DI]
        
        CMP AL, 0    ; Check for end of string1
        JE STR1_END
        
        CMP AL, BL
        JNE STRINGS_DIFFERENT
        
        INC SI
        INC DI
        JMP CMP_LOOP
        
    STR1_END:
        CMP BL, 0    ; Check if string2 also ended
        JNE STRINGS_DIFFERENT
        
        MOV AL, 1    ; Strings are equal
        JMP CMP_DONE
        
    STRINGS_DIFFERENT:
        MOV AL, 0    ; Strings are different
        
    CMP_DONE:
        POP DI
        POP SI
        POP CX
        RET
COMPARE_STRINGS ENDP


; Clear screen
CLEAR_SCREEN PROC
    MOV AH, 0
    MOV AL, 3
    INT 10H
    RET
CLEAR_SCREEN ENDP 


; Display main menu
DISPLAY_MENU PROC
    PRINT_PROMPT MENU_TITLE
    PRINT_PROMPT MENU_OPT1
    PRINT_PROMPT MENU_OPT2
    PRINT_PROMPT MENU_OPT3
    PRINT_PROMPT MENU_PROMPT
    
    RET
DISPLAY_MENU ENDP 


; Display game instructions
DISPLAY_INSTRUCTIONS PROC
    CALL CLEAR_SCREEN
    
    PRINT_PROMPT INSTRUCTIONS
    
    PRINT_PROMPT PRESS_KEY

    MOV AH, 1
    INT 21H
    
    RET
DISPLAY_INSTRUCTIONS ENDP 



; -------------------- MAIN GAME PROCEDURES --------------  ;;

PLAY_GAME PROC
    ; Initialize game state
    MOV PLAYER1_SCORE, 0
    MOV PLAYER2_SCORE, 0
    MOV PLAYER1_LIFELINE, 2
    MOV PLAYER2_LIFELINE, 2
    MOV CURRENT_PLAYER, 1
    MOV CURRENT_LEVEL, 1 
    MOV CURRENT_QUES_NUM, 1
    MOV LIFELINE_ACTIVE, 0
    
    GAME_LOOP:
        ; Check if we've completed all questions/levels
        CMP CURRENT_QUES_NUM,9 
        JAE END_GAME
        
        ; Debug check for level boundaries
        CMP CURRENT_LEVEL, 0
        JLE RESET_LEVEL 
        
        ;CMP CURRENT_QUES_NUM, 8
        ;JG END_GAME  
        
        JMP CONTINUE_GAME
        
    RESET_LEVEL:
        MOV CURRENT_LEVEL, 1
        MOV CURRENT_QUES_NUM, 1 
        
        
    CONTINUE_GAME:
        
        CALL CLEAR_SCREEN
        
        ; Display current player

        PRINT_PROMPT P_MSG

        MOV AH, 2
        MOV DL, CURRENT_PLAYER
        ADD DL, '0'  ; Convert to ASCII
        INT 21H
        
        NEWLINE_MACRO
        
        ; Display current level
        PRINT_PROMPT L_MSG
        
        MOV AH, 2
        MOV DL, CURRENT_LEVEL
        ADD DL, '0'  ; Convert to ASCII
        INT 21H 
        
        PRINT ' Q:' 
        
        NEWLINE_MACRO
        
        MOV AH, 2
        MOV DL, CURRENT_QUES_NUM
        ADD DL, '0'
        INT 21H
        
        
        
        ;; ------- Display score & lifelines -----------;; 
        
        NEWLINE_MACRO
        
        PRINT_PROMPT LIFELINE_MSG2
        
        ; Display correct number of lifelines based on current player
        CMP CURRENT_PLAYER, 1
        JNE SHOW_P2_LIFELINE
                             
        MOV AH, 2
        MOV DL, PLAYER1_LIFELINE
        ADD DL, '0'  ; Convert to ASCII
        INT 21H
        
        ; print score 
        PRINT_PROMPT SCORE_MSG
 
        
        MOV AH, 02
        MOV DL, PLAYER1_SCORE
        ADD DL, '0'
        INT 21H
        JMP QUESTION_SECTION
        
        SHOW_P2_LIFELINE: 
            MOV AH, 2
            MOV DL, PLAYER2_LIFELINE
            ADD DL, '0'  ; Convert to ASCII
            INT 21H
            
            ;print score
            PRINT_PROMPT SCORE_MSG
            
                    
            MOV AH, 2
            MOV DL, PLAYER2_SCORE
            ADD DL, '0'
            INT 21H 
        
        
        ; --------------- Q & A Section ------------;
        
        
        QUESTION_SECTION:
            ; Display question based on current level 
            NEWLINE_MACRO
            CALL DISPLAY_QUESTION
            
            ; Get user's answer
            CALL GET_ANSWER
            
            ; Check if answer is correct
            CALL CHECK_ANSWER 
                             
                             
            ;check if lifeline active
            
            CMP LIFELINE_ACTIVE, 1
            JE CONTINUE_GAME
            
            print 'LL inactive: move ahead'   ;debug
            call CLEAR_HIDDEN_OPTIONS
            
            
            ;--------correct answer && or move on-----------;
            
            
            INC CURRENT_QUES_NUM   ;increase current ques number (index)
            
            ; Switch to next player
            CMP CURRENT_PLAYER, 1
            JNE SWITCH_TO_P1
            
            MOV CURRENT_PLAYER, 2
            JMP PLAYER_SWITCHED
        
        SWITCH_TO_P1:
            MOV CURRENT_PLAYER, 1
            
            
            
            ; Increment level after player 2's turn
            MOV AL, CURRENT_LEVEL
            INC AL
            MOV CURRENT_LEVEL, AL
            ;INC CURRENT_LEVEL
            
            ; Debug display of current level
            PUSH AX     
                    
            NEWLINE_MACRO
            PRINT_PROMPT NEXTLEVEL_MSG
            
            MOV AH, 2
            MOV DL, CURRENT_LEVEL
            ADD DL, '0'  ; Convert to ASCII
            INT 21H
            POP AX
        
        PLAYER_SWITCHED:
            ; Display message
            PRINT_PROMPT NEXT_PLAYER_MSG
    
            ; Wait for key press
            PRINT_PROMPT PRESS_KEY
    
            MOV AH, 1
            INT 21H
            
            JMP GAME_LOOP
        
    END_GAME:
        CALL CLEAR_SCREEN
        
        ; Display game over message

        PRINT_PROMPT GAMEOVER_MSG
        
        ; Wait for a bit
        MOV CX, 0FFFFh 
        
    DELAY_LOOP:
        
        ; Determine winner  
        
        NEWLINE_MACRO
        print '---Game Score ---'
        
        SHOW_SCORES:
            ; Display final scores 
            NEWLINE_MACRO 
            
            PRINT_PROMPT FIRST_PLAYER  
            print ' score: '
            
            MOV AH, 2
            MOV DL, PLAYER1_SCORE
            ADD DL, '0'
            INT 21H 
            
            NEWLINE_MACRO
            
            PRINT_PROMPT SECOND_PLAYER
            print ' score: '
            
            MOV AH, 2
            MOV DL, PLAYER2_SCORE
            ADD DL, '0'
            INT 21H   
                    
        ;p1 score == p2 score ? game over : (p1/p2 wins)
        MOV AL, PLAYER1_SCORE
        CMP AL, PLAYER2_SCORE
        JG PLAYER1_WINS
        JL PLAYER2_WINS
        
                    
        NEWLINE_MACRO
        
        print 'Game Draw!'
        
        JMP GAME_OVER 
        
        PLAYER1_WINS:
        
            NEWLINE_MACRO
            PRINT_PROMPT WINNER_MSG
            PRINT_PROMPT SECOND_PLAYER 
            
            JMP GAME_OVER
        
        PLAYER2_WINS:
        
            NEWLINE_MACRO
            PRINT_PROMPT WINNER_MSG
            PRINT_PROMPT SECOND_PLAYER
        
        
        GAME_OVER:
             
            NEWLINE_MACRO
            
            print 'Want to play again? (0/1) : '
            MOV AH, 1
            INT 21H
            SUB AL, '0'
            
            CMP AL, 1
            JNE EXIT_GAME
            JE MENU_LOOP
            
        
        RET
PLAY_GAME ENDP 


; --------------Display current question  ------ 
; -----------TODO: MAJOR MODIFICATION HERE -----  

DISPLAY_QUESTION PROC 
        
    ; Calculate offset in question table
    MOV AL, CURRENT_QUES_NUM
    DEC AL              ; question 1 starts at index 0
    
    ; Safety check for question range
    CMP AL, 0
    JGE LEVEL_IN_RANGE
    MOV AL, 0           ; Default to first level if invalid
    
    LEVEL_IN_RANGE:
        CMP AL, 7
        JLE LEVEL_NOT_TOO_HIGH
        MOV AL, 7          ; Cap at question 8 (index 7)
    
    LEVEL_NOT_TOO_HIGH: 
        
        MOV BL, 12          ; 6 words (12 bytes) per question entry
        MUL BL
        MOV SI, AX
        
        ; Display question text
        MOV BX, Q_TABLE[SI]
        MOV DX, BX
        MOV AH, 9
        INT 21H
        
        NEWLINE_MACRO
        
        ;------ OPTION DISPLAY LOGIC (based on lifeline active status) -------
        print 'LL Status: ' 
        
        MOV AH, 2
        MOV DL, LIFELINE_ACTIVE
        ADD DL, '0'
        INT 21H
        
        NEWLINE_MACRO
        
        CMP LIFELINE_ACTIVE, 1
        JNE DISPLAY_OPTIONS 
        CALL USE_LIFELINE
    
    
    
    ;SHOW_ALL_OPTIONS:
    
    DISPLAY_OPTIONS:
        ; Display option A if not hidden
        CMP OPTION_HIDE[0], 1
        JE SKIP_OPT_A
        
        MOV BX, Q_TABLE[SI+2]  ; Option A
        MOV DX, BX
        MOV AH, 9
        INT 21H
        
        CALL NEWLINE
        
        SKIP_OPT_A:
            ; Display option B if not hidden
            CMP OPTION_HIDE[1], 1
            JE SKIP_OPT_B
            
            MOV BX, Q_TABLE[SI+4]  ; Option B
            MOV DX, BX
            MOV AH, 9
            INT 21H
            
            CALL NEWLINE
        
        SKIP_OPT_B:
            ; Display option C if not hidden
            CMP OPTION_HIDE[2], 1
            JE SKIP_OPT_C
            
            MOV BX, Q_TABLE[SI+6]  ; Option C
            MOV DX, BX
            MOV AH, 9
            INT 21H
            
            CALL NEWLINE
        
        SKIP_OPT_C:
            ; Display option D if not hidden
            CMP OPTION_HIDE[3], 1
            JE SKIP_OPT_D
            
            MOV BX, Q_TABLE[SI+8]  ; Option D
            MOV DX, BX
            MOV AH, 9
            INT 21H
            
            CALL NEWLINE
        
        SKIP_OPT_D:
        
        
            ;CALL CLEAR_HIDDEN_OPTIONS ;clear hidden options for consistency
    RET
DISPLAY_QUESTION ENDP  



; Implement lifeline - hide 2 wrong options   


USE_LIFELINE PROC
    ; Get correct answer for current question
    MOV AL, CURRENT_QUES_NUM
    DEC AL              ; ques 1 starts at index 0
    MOV BL, 12          ; 6 words (12 bytes) per question entry
    MUL BL
    MOV SI, AX
    
    MOV BX, Q_TABLE[SI+10]  ; Correct answer location
    XOR AH, AH
    MOV AL, [BX]        ; Get correct answer (1-4)
    DEC AL              ; Convert to 0-3 for array indexing
    
    ; Mark correct option as "not to hide"
    MOV BL, AL
    MOV OPTION_HIDE[BX], 0 
    ;MOV OPTION_HIDE[BL], 0
    
    ; Hide 2 wrong options randomly
    MOV CX, 2     ; Need to hide 2 options
    MOV BX, 0     ; Start with option A
    
    HIDE_LOOP:
        CMP BX, 4       ; Check if we're past option D
        JL CHECK_HIDE
        MOV BX, 0       ; Loop back to option A
        
        CHECK_HIDE:
            CMP OPTION_HIDE[BX], 1  ; Already hidden?
            JE NEXT_OPTION
            
            MOV AL, CURRENT_QUES_NUM
            DEC AL          ; Level 1 starts at index 0
            MOV DL, 12      ; 6 words (12 bytes) per question entry
            MUL DL
            MOV SI, AX
            
            MOV DI, Q_TABLE[SI+10]  ; Correct answer location
            XOR AH, AH      ; MAKE ah 0
            MOV AL, [DI]    ; Get correct answer (1-4)
            DEC AL          ; Convert to 0-3 for array indexing
            
            ;CMP AL, BL 
            CMP AX, BX         ; Is this the correct option?
            JE NEXT_OPTION      ; Don't hide correct option
            
            ; Hide a wrong option
            MOV OPTION_HIDE[BX], 1
            DEC CX           ; One option hidden
            CMP CX, 0
            JE HIDE_DONE  ; 2 options hidden done
        
        NEXT_OPTION:
            INC BX         
            JMP HIDE_LOOP
        
    HIDE_DONE:
    RET
USE_LIFELINE ENDP



; Get user's answer
GET_ANSWER PROC
    GET_CHOICE:
        ; Display prompt
        PRINT_PROMPT ANSWER_PROMPT
        
        ; Get user input
        MOV AH, 1
        INT 21H
        MOV USER_CHOICE, AL
        
        ; Convert to uppercase if needed
        CMP USER_CHOICE, 'a'  ; comparing with 97
        JL CHECK_VALID 
        
        CMP USER_CHOICE, 'd'  ; if within 97-100
        JG INVALID_CHOICE  
        
        SUB USER_CHOICE, 32   ; Convert to uppercase  
        
        
                 
        ; comparing with 65 - 68
        CHECK_VALID:
            CMP USER_CHOICE, 'A'
            JL INVALID_CHOICE
            CMP USER_CHOICE, 'D'
            JG INVALID_CHOICE
        
        ; Convert from letter to number (A=1, B=2, C=3, D=4)
        SUB USER_CHOICE, 'A'
        INC USER_CHOICE
        
        ; Check if this option is hidden (lifeline)
        ;MOV AL, USER_CHOICE
        ;DEC AL              ; convert to 0 based indexing
        ;XOR AH, AH
        ;MOV BL, AL
        
        ;CMP OPTION_HIDE[BX], 1
        ;JE INVALID_CHOICE    ; Can't select a hidden option
        
        JMP CHOICE_DONE
        
        INVALID_CHOICE:
            ; Display error message
            NEWLINE_MACRO
            
            PRINT_PROMPT INVALID_MSG
            
            JMP GET_CHOICE
        
    CHOICE_DONE:
        RET
GET_ANSWER ENDP

; Check if user's answer is correct
CHECK_ANSWER PROC
    ; Get correct answer for current question
    MOV AL, CURRENT_QUES_NUM
    DEC AL              ; Level 1 starts at index 0
    
    ; Safety check for level boundaries
    CMP AL, 0
    JGE CHECK_LEVEL_HIGH
    MOV AL, 0
    
    CHECK_LEVEL_HIGH:
        CMP AL, 9
        JLE LEVEL_VALID
        MOV AL, 9
    
    LEVEL_VALID:
        MOV BL, 12          ; 6 words (12 bytes) per question entry
        MUL BL
        MOV SI, AX
        
        MOV BX, Q_TABLE[SI+10]  ; Correct answer location
        XOR AH, AH  ; make AH 0
        MOV AL, [BX]        ; Get correct answer (1-4)
        
        ; Compare with user's choice
        CMP AL, USER_CHOICE
        JNE WRONG_ANSWER
        
        ; Correct answer
        PRINT_PROMPT CORRECT_MSG
        MOV LIFELINE_ACTIVE, 0
        
        ; Increment score for current player
        CMP CURRENT_PLAYER, 1
        JNE INC_P2_SCORE
    
        INC PLAYER1_SCORE
        JMP ANSWER_CHECKED
    
    INC_P2_SCORE:
        INC PLAYER2_SCORE
        JMP ANSWER_CHECKED
    
    WRONG_ANSWER:
        ; Wrong answer
        PRINT_PROMPT WRONG_MSG
        
        
        ;;; -------- TODO: need to implement the feature------- DONE 99%
        
        ;check current player & if there is lifeline
        CMP CURRENT_PLAYER, 1
        JNE P2_LIFELINE_PROCESS
        
        ; check p1 lifeline -> if lifeline==0 ? jmp ans_checked : proceed to apply
        
        CMP PLAYER1_LIFELINE, 0
        JE ANSWER_CHECKED 
        CALL LIFELINE_PROCESS ; initiate lifeline process & take input
        
        
        ;check if lifeline was active ? don't process : process
        CMP LIFELINE_ACTIVE, 1
        JNE ANSWER_CHECKED
  
        ; decrease lifeline
        DEC PLAYER1_LIFELINE
        JMP GAME_LOOP 
        
        
        ;----- check the entire process for p2----
        P2_LIFELINE_PROCESS:
            CMP PLAYER2_LIFELINE, 0
            JE ANSWER_CHECKED
            CALL LIFELINE_PROCESS
            
            CMP LIFELINE_ACTIVE, 1
            JNE ANSWER_CHECKED
            DEC PLAYER2_LIFELINE 
            JMP GAME_LOOP
            
         

    
    ANSWER_CHECKED:
    RET
CHECK_ANSWER ENDP


LIFELINE_PROCESS PROC 
    
    ;check if lifeline was active ? don't process : process
    CMP LIFELINE_ACTIVE, 1
    JE LIFELINE_WAS_ACTIVE
    
    
    PRINT_PROMPT LIFELINE_HINT ;prompt user to use lifeline : input 0/1       
    
    MOV AH, 1
    INT 21H 
    SUB AL, '0'
    
    CMP AL, 1 ;if user input 1-> apply lifeline
    JNE LIFELINE_PROCESS_DONE 
    
    print 'apply lifeline active'
    MOV LIFELINE_ACTIVE, 1; udpate active status
    PRINT_PROMPT LIFELINE_MSG  ; prompt user that lifeline used 
    JMP LIFELINE_PROCESS_DONE
    
     
    ;lifeline was active: tai ekhon inactive kore answer checked e jump 
    LIFELINE_WAS_ACTIVE: 
        ;DEBUG: 
        NEWLINE_MACRO
        print 'life was active'
        newline_macro
        MOV LIFELINE_ACTIVE, 0
        JMP LIFELINE_PROCESS_DONE 
      
    LIFELINE_PROCESS_DONE:
        
    
    RET
    
LIFELINE_PROCESS ENDP  


CLEAR_HIDDEN_OPTIONS PROC
    ; Clear option hide array
    MOV OPTION_HIDE[0], 0
    MOV OPTION_HIDE[1], 0
    MOV OPTION_HIDE[2], 0
    MOV OPTION_HIDE[3], 0
    
    RET

CLEAR_HIDDEN_OPTIONS ENDP


END MAIN