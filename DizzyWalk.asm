; ============================================================
;  DIZZY WALK  -  MASM Console Edition
;  COAL Semester Project  -  Spring 2026
;  Converted from HTML/JS to x86 Assembly (Irvine32)
; ============================================================
; Include order matters:
;   1. Irvine32.inc  -- defines colour name constants (white, gray, etc.)
;   2. DizzyWalk.inc -- uses those names for COL_* aliases + adds macros
INCLUDE Irvine32.inc
INCLUDE DizzyWalk.inc

; -------- DATA --------
.data
  ; Grid (flat row-major: grid[r][c] = grid[r*WORLD_COLS + c])
  grid          BYTE WORLD_SIZE DUP(TILE_EMPTY)
  
  ; Camera (top-left of the view in world coordinates)
  camX          DWORD 0
  camY          DWORD 0

  ; Professor / game state
  profName      BYTE 32  DUP(0)
  profX         DWORD 10              ; current row
  profY         DWORD 5               ; current col
  startX        DWORD 10
  startY        DWORD 5
  destX         DWORD 2
  destY         DWORD 57             ; COLS-3
  wallet        DWORD 0
  hasKey        BYTE  1
  coins         DWORD 0
  treasures     DWORD 0
  stamina       DWORD 100
  maxStamina    DWORD 100
  steps         DWORD 0
  gameOver      BYTE  0
  moveMode      BYTE  0              ; 0=keyboard,1=random
  maxSteps      DWORD 0
  gameSpeed     DWORD 100            ; ms per random step
  outcomeCode   BYTE  0              ; 1=pit 2=homekey 3=homeno 4=exhaust 5=maxstep
  gameRestart   BYTE  0              ; 1=restart, 0=quit
  hasAngel      BYTE  0              ; +1 health
  isInfinite    BYTE  0              ; infinite stamina

  ; Movement scratch
  newRow        DWORD 0
  newCol        DWORD 0
  tempDW        DWORD 0
  lastMoveTime  DWORD 0              ; for timing random moves
  patternIdx    DWORD 0              ; for predefined pattern mode
  lastDir       DWORD 0              ; last direction taken (for momentum)
  difficulty    BYTE  2              ; 1=Easy, 2=Normal, 3=Hard
  cntWalls      DWORD 60
  cntPits       DWORD 20
  cntRedbulls   DWORD 15

  ; Status message buffer (shown on STAT_ROW)
  statusBuf     BYTE  38 DUP(' '), 0
  statusBuf2    BYTE  38 DUP(' '), 0
  statusBuf3    BYTE  38 DUP(' '), 0

  ; ---- Prompts ----
  strTitle1     BYTE "       D I Z Z Y   W A L K          ",0
  strTitle2     BYTE "  - COAL Semester Project 2026 -    ",0
  strName       BYTE "Enter Professor Name: ",0
  strMode       BYTE "Mode [K]eyboard / [R]andom: ",0
  strMaxSteps   BYTE "Max Steps (0=Endless): ",0
  strDiff       BYTE "Difficulty [1]Easy [2]Normal [3]Hard: ",0
  strPressKey   BYTE "Press any key to begin adventure...",0

  ; ---- HUD labels ----
  strSteps      BYTE "Steps:",0
  strDollar     BYTE "  $",0
  strStamina    BYTE "  Stamina: ",0
  strSlash      BYTE "/",0
  strKeySafe    BYTE "  Key:SAFE",0
  strKeyLost    BYTE "  Key:LOST",0
  strCoins      BYTE "  Coins:",0
  strModeK      BYTE "  [KEYBOARD]",0
  strModeR      BYTE "  [RANDOM]  ",0
  strSep        BYTE "------------------------------------------------------------",0
  strControls   BYTE "Controls: W=Up S=Down A=Left D=Right  Q=Quit",0
  
  ; ---- Splash/Config Strings ----
  strAscii1     BYTE "  #####  #  ##### ##### #   #   #   #  ###  #     # #",0
  strAscii2     BYTE "  #    # #     #     #   # #    #   # #   # #     # #",0
  strAscii3     BYTE "  #    # #    #     #     #     # # # ##### #     ## ",0
  strAscii4     BYTE "  #####  #  ##### #####   #      # #  #   # ##### # #",0
  strAscii5     BYTE "                                                     ",0
  
  strDescHdr    BYTE "[ DESCRIPTION ]",0
  strDescLine1  BYTE " Dizzy Walk simulates a professor trying to",0
  strDescLine2  BYTE " find home after a CS holiday party. ",0
  
  strStatusHdr  BYTE "[ STATUS ]",0
  strState      BYTE " > State:  Disoriented",0
  strDest       BYTE " > Destination: Home",0
  strDist       BYTE " > Distance: Unknown",0
  
  strSplashSep  BYTE "--------------------------------------------",0
  strPressAny   BYTE "  >> PRESS ANY KEY TO BEGIN ADVENTURE <<  ",0
  strGameTitle  BYTE "Dizzy Walk - MASM Edition",0

  strConfigHdr  BYTE ">>> ADVENTURE CONFIGURATION <<<",0
  
  ; ---- Dashboard Strings ----
  dashTitle     BYTE "=== DIZZY WALK ===",0
  dashSchool    BYTE "NUCES COAL Spr2026",0
  dashLine      BYTE "---------------------------",0
  dashWallet    BYTE "Wallet: ",0
  dashKey       BYTE "Key:    ",0
  dashSteps     BYTE "Steps:  ",0
  dashCoins     BYTE "Coins:  ",0
  dashPos       BYTE "Pos:    ",0
  dashDiff      BYTE "Diff:   ",0
  strDiff0      BYTE "EASY  ",0
  strDiff1      BYTE "NORMAL",0
  strDiff2      BYTE "HARD  ",0
  dashMode      BYTE "Mode:   ",0
  dashControls  BYTE "-- CONTROLS --",0
  dashMove      BYTE "W/A/S/D Arrows: Move",0
  dashPause     BYTE "P/Space: Pause",0
  dashQuit      BYTE "Q: Quit  R: Restart",0
  dashEvent     BYTE "-- EVENT LOG --",0
  strYes        BYTE "YES",0
  strNo         BYTE "NO ",0
  strComma      BYTE ",",0
  dashPwr      BYTE "Power:  ",0
  strAngel     BYTE "ANGEL",0
  strInfinite  BYTE "INFINITE",0

  ; ---- Tile event messages (exactly 24 chars + null) ----
  msgCoin       BYTE "Redbull! +3Stam +10Coins",0
  msgTreasure   BYTE "Redbull XL!+25Stam+100C",0
  msgKeyRecov   BYTE "Spare key found!        ",0
  msgStumbLost  BYTE "Stumbled! Key dropped!  ",0
  msgStumbKept  BYTE "Stumbled! Key safe.     ",0
  msgPit        BYTE "The professor fell in a pit!",0
  msgLake       BYTE "The professor drowned in the lake!",0
  msgHomeKey    BYTE "Reached home! Slept in bed.",0
  msgHomeNo     BYTE "No key! Slept outside.     ",0
  msgExhausted  BYTE "Collapsed from exhaustion! ",0
  msgMaxSteps   BYTE "Max steps! Adventure over. ",0
  msgWall       BYTE "Blocked!                ",0
  msgReady      BYTE "WASD / Arrow keys. Q=Quit",0
  msgAngel      BYTE "GUARDIAN ANGEL! +1 Life  ",0
  msgInfinite   BYTE "INFINITE STAMINA active! ",0
  msgAngelSave  BYTE "ANGEL SAVED YOU!        ",0
  msgStartSuffix BYTE " starts adventure! ",0

  ; ---- Game-over banner ----
  strGoWin      BYTE 13,10,"*** The professor reached home safely and slept in his bed. ***",13,10,0
  strGoPit      BYTE 13,10,"*** The professor fell in a pit! ***",13,10,0
  strGoLake     BYTE 13,10,"*** The professor drowned in the lake! ***",13,10,0
  strGoNoKey    BYTE 13,10,"*** The professor doesn't have the key and slept outside. ***",13,10,0
  strGoExhaust  BYTE 13,10,"*** The professor collapsed from exhaustion! ***",13,10,0
  strGoMaxStep  BYTE 13,10,"*** Max steps reached! ***",13,10,0
  strLogSaved   BYTE "Adventure log saved: dizzy_walk_log.txt",0
  strAnyKey     BYTE "Press any key to exit...",0
  
  ; ---- Score System ----
  highScore     DWORD 0
  hsFileName    BYTE "highscore.dat",0
  logLblScore   BYTE "Final Score: ",0
  logLblHS      BYTE "High Score : ",0
  
  ; Lookup tables for fast rendering
  tileChars     BYTE CH_EMPTY, CH_WALL, CH_LAKE, CH_PIT, CH_COIN, CH_TREAS, CH_STUMB, CH_HOME, CH_START, CH_PATH, CH_ANGEL, CH_INFINITE
  tileColors    DWORD COL_EMPTY, COL_WALL, COL_LAKE, COL_PIT, COL_COIN, COL_TREASURE, COL_STUMBLE, COL_HOME, COL_START, COL_PATH, COL_ANGEL, COL_INFINITE
  lastColor     DWORD 0FFFFFFFFh

  ; ---- Log strings ----
  logFileName   BYTE "dizzy_walk_log.txt",0
  logFileHnd    DWORD 0
  logBytesWr    DWORD 0
  logBuf        BYTE 8192 DUP(0)
  logPos        DWORD 0              ; write cursor in logBuf

  logEventHdr   BYTE 13,10,"---- ADVENTURE JOURNAL ----",13,10,0
  logStepPrefix BYTE "[Step ",0
  logStepSuffix BYTE "] ",0
  logAt         BYTE " at (",0
  strCloseP     BYTE ")",0
  logHdr        BYTE "+===========================================+",13,10
                BYTE "|      DIZZY WALK  --  ADVENTURE LOG        |",13,10
                BYTE "+===========================================+",13,10,13,10,0
  logLblName    BYTE "Professor  : ",0
  logLblSteps   BYTE "Steps      : ",0
  logLblWallet  BYTE "Wallet     : $",0
  logLblKey     BYTE "Key        : ",0
  logLblCoins   BYTE "Coins      : ",0
  logLblTreas   BYTE "Treasures  : ",0
  logLblOut     BYTE "Outcome    : ",0
  logCRLF       BYTE 13,10,0
  logEnd        BYTE 13,10,"+--- END OF ADVENTURE LOG ---+",13,10,0

  logOutPit     BYTE "Fell into a Pit",0
  logOutLake    BYTE "Drowned in the Lake",0
  logOutWin     BYTE "Reached Home with key - WIN",0
  logOutNoKey   BYTE "Reached Home without key - SLEPT OUTSIDE",0
  logOutExhaust BYTE "Collapsed from Exhaustion",0
  logOutMaxStep BYTE "Max Steps Reached",0

  ; ---- Leaderboard Data ----
  LB_SIZE       EQU 5
  lbNames       BYTE LB_SIZE DUP(24 DUP(0)) ; 5 names, max 23 chars
  lbScores      DWORD LB_SIZE DUP(0)
  lbCount       DWORD 0
  lbFileName    BYTE "leaderboard.dat",0
  strLBHdr      BYTE "--- TOP ADVENTURERS ---",0
  strLBNone     BYTE "(No scores yet)",0
  lbPos         DWORD 0
  LB_COL        EQU DASH_COL
  LB_ROWS       EQU 5
  strStatOpts   BYTE " [R] Restart    [M] Main Menu    [Q] Quit",0
  strTitleText  BYTE "Dizzy Walk: Professor's Adventure",0

  ; ---- Sound Settings ----
  soundFile     BYTE "music.wav",0
  soundWin      BYTE "win.wav",0
  soundLose     BYTE "lose.wav",0
  soundStart    BYTE "start.wav",0
  soundStep     BYTE "step.wav",0
  soundTreasure BYTE "treasure.wav",0
  SND_ASYNC     EQU 0001h
  SND_LOOP      EQU 0008h
  SND_NODEFAULT EQU 0002h
  SND_FILENAME  EQU 20000h
  
  ; ---- MCI Commands (for concurrent music) ----
  mciOpen       BYTE 'open "music.wav" alias bgm',0
  mciPlay       BYTE "play bgm from 0 repeat",0
  mciStop       BYTE "stop bgm",0
  mciClose      BYTE "close bgm",0

; ---- Windows API Declarations ----
PlaySoundA PROTO,
  pszSound:PTR BYTE, 
  hmod:DWORD, 
  fdwSound:DWORD

mciSendStringA PROTO,
  lpstrCommand:PTR BYTE,
  lpstrRetString:PTR BYTE,
  uRetLen:DWORD,
  hwndCallback:DWORD

mciSendStringA PROTO,
  lpstrCommand:PTR BYTE,
  lpstrRetString:PTR BYTE,
  uRetLen:DWORD,
  hwndCallback:DWORD

; ============================================================
.code
; ============================================================

; ----------------------------------------------------------
; gridAddr  EAX=row EBX=col  =>  ECX = flat offset
; ----------------------------------------------------------
gridAddr PROC
  push eax
  push edx
  mov  ecx, WORLD_COLS
  mul  ecx
  add  eax, ebx
  mov  ecx, eax
  pop  edx
  pop  eax
  ret
gridAddr ENDP

; ----------------------------------------------------------
; getTile  EAX=row EBX=col  =>  EAX = tile value
; ----------------------------------------------------------
getTile PROC
  call gridAddr
  movzx eax, grid[ecx]
  ret
getTile ENDP

; ----------------------------------------------------------
; setTile  EAX=row EBX=col  DL=tile
; ----------------------------------------------------------
setTile PROC
  push edx
  call gridAddr
  pop  edx
  mov  grid[ecx], dl
  ret
setTile ENDP

; ----------------------------------------------------------
; setStatus  EDX = ptr to null-terminated string
; ----------------------------------------------------------
setStatus PROC
  pushad
  
  ; Shift messages down: 2->3, 1->2
  mov  esi, OFFSET statusBuf2
  mov  edi, OFFSET statusBuf3
  mov  ecx, 39
  rep  movsb
  
  mov  esi, OFFSET statusBuf
  mov  edi, OFFSET statusBuf2
  mov  ecx, 39
  rep  movsb

  ; Clear and set statusBuf (the newest)
  push edx
  mov  edi, OFFSET statusBuf
  mov  ecx, 37
  mov  al,  ' '
  rep  stosb
  mov  BYTE PTR statusBuf+37, 0
  pop  esi
  mov  edi, OFFSET statusBuf
  mov  ecx, 37
ss_cp: mov  al, [esi]
  cmp  al,  0
  je   ss_done
  mov  [edi], al
  inc  esi
  inc  edi
  loop ss_cp
ss_done:
  ; ---- REAL-TIME LOGGING TO logBuf ----
  cmp  logPos, 7000        ; Safety check
  ja   ss_skipLog
  
  ; "[Step "
  mov  esi, OFFSET logStepPrefix
  call appendLog
  ; Step Number
  mov  eax, steps
  call appendLogNum
  ; "] "
  mov  esi, OFFSET logStepSuffix
  call appendLog
  ; Message
  popad                    ; Restore original EDX to ESI for appendLog
  pushad
  mov  esi, edx
  call appendLog
  ; " at (x,y)"
  mov  esi, OFFSET logAt
  call appendLog
  mov  eax, profX
  call appendLogNum
  mov  esi, OFFSET strComma
  call appendLog
  mov  eax, profY
  call appendLogNum
  mov  esi, OFFSET strCloseP
  call appendLog
  ; CRLF
  mov  esi, OFFSET logCRLF
  call appendLog
  
ss_skipLog:
  popad
  ret
setStatus ENDP

; ----------------------------------------------------------
; canMove   newRow/newCol already set  =>  EAX=1 ok, 0 blocked
; ----------------------------------------------------------
canMove PROC
  push ebx
  push ecx
  mov eax, newRow
  mov ebx, newCol
  cmp eax, 0
  jl  cm_no
  cmp eax, WORLD_ROWS
  jge cm_no
  cmp ebx, 0
  jl  cm_no
  cmp ebx, WORLD_COLS
  jge cm_no
  call getTile
  cmp  eax, TILE_WALL
  je   cm_no
  mov  eax, 1
  jmp  cm_done
cm_no:
  xor  eax, eax
cm_done:
  pop  ecx
  pop  ebx
  ret
canMove ENDP

; ----------------------------------------------------------
; buildMaze  -- populate grid with random obstacles
; ----------------------------------------------------------
buildMaze PROC
  pushad
  
  ; Set counts based on difficulty
  movzx eax, difficulty
  cmp   eax, 1
  je    bm_cfgEasy
  cmp   eax, 3
  je    bm_cfgHard
  ; Normal
  mov   cntWalls, 60
  mov   cntPits, 20
  mov   cntRedbulls, 15
  jmp   bm_cfgDone
bm_cfgEasy:
  mov   cntWalls, 20
  mov   cntPits, 5
  mov   cntRedbulls, 35
  jmp   bm_cfgDone
bm_cfgHard:
  mov   cntWalls, 120
  mov   cntPits, 45
  mov   cntRedbulls, 8
bm_cfgDone:

  ; Clear world
  mov  edi, OFFSET grid
  mov  ecx, WORLD_SIZE
  mov  al,  TILE_EMPTY
  rep  stosb

  ; -- Random walls --
  mov  esi, cntWalls
bm_wl: push esi
  mov  eax, (WORLD_ROWS-4)
  call RandomRange
  add  eax, 2
  mov  tempDW, eax
  mov  eax, 8
  call RandomRange
  add  eax, 5          ; length 5-12
  mov  ecx, eax
  mov  eax, WORLD_COLS-4
  call RandomRange
  add  eax, 2
  mov  ebx, eax
bm_ws: push ecx
  push ebx
  mov  eax, tempDW
  ; Check if it's too close to start (startX, startY)
  sub  eax, startX
  imul eax, eax
  mov  edx, ebx
  sub  edx, startY
  imul edx, edx
  add  eax, edx
  cmp  eax, 25          ; skip within 5 units
  jl   bm_wskip
  mov  eax, tempDW
  mov  dl,  TILE_WALL
  call setTile
bm_wskip:
  pop  ebx
  inc  ebx
  pop  ecx
  loop bm_ws
  pop  esi
  dec  esi
  jnz  bm_wl

  ; -- 4 lake blobs (3x4 rectangles) --
  mov  esi, 4
bm_ll: push esi
  mov  eax, WORLD_ROWS-6
  call RandomRange
  add  eax, 3
  mov  tempDW, eax
  mov  eax, WORLD_COLS-8
  call RandomRange
  add  eax, 4
  mov  edi, eax        ; save col start
  mov  ecx, 3          ; rows
bm_lr: push ecx
  push edi
  mov  ecx, 4          ; cols
bm_lc: push ecx
  push edi
  mov  eax, tempDW
  mov  ebx, edi
  ; check distance to start
  sub  eax, startX
  imul eax, eax
  mov  edx, ebx
  sub  edx, startY
  imul edx, edx
  add  eax, edx
  cmp  eax, 25
  jl   bm_lskip
  mov  eax, tempDW
  mov  ebx, edi
  call getTile
  cmp  eax, TILE_EMPTY
  jne  bm_lskip
  mov  eax, tempDW
  mov  ebx, edi
  mov  dl,  TILE_LAKE
  call setTile
bm_lskip:
  pop  edi
  inc  edi
  pop  ecx
  loop bm_lc
  pop  edi
  pop  ecx
  inc  tempDW
  loop bm_lr
  pop  esi
  dec  esi
  jnz  bm_ll

  ; Pits based on difficulty
  mov  esi, cntPits
bm_pl: push esi
  mov  eax, WORLD_ROWS-4
  call RandomRange
  add  eax, 2
  mov  tempDW, eax
  mov  eax, WORLD_COLS-4
  call RandomRange
  add  eax, 2
  mov  ebx, eax
  mov  eax, tempDW
  ; distance check
  sub  eax, startX
  imul eax, eax
  mov  edx, ebx
  sub  edx, startY
  imul edx, edx
  add  eax, edx
  cmp  eax, 25
  jl   bm_pskip
  mov  eax, tempDW
  call getTile
  cmp  eax, TILE_EMPTY
  jne  bm_pskip
  mov  eax, tempDW
  mov  dl,  TILE_PIT
  call setTile
bm_pskip:
  pop  esi
  dec  esi
  jnz  bm_pl

  ; Coins x50
  mov  esi, 50
bm_cl: push esi
  mov  eax, WORLD_ROWS-2
  call RandomRange
  add  eax, 1
  mov  tempDW, eax
  mov  eax, WORLD_COLS-2
  call RandomRange
  add  eax, 1
  mov  ebx, eax
  mov  eax, tempDW
  call getTile
  cmp  eax, TILE_EMPTY
  jne  bm_cskip
  mov  eax, tempDW
  mov  dl,  TILE_COIN
  call setTile
bm_cskip:
  pop  esi
  dec  esi
  jnz  bm_cl

  ; Treasures x10
  mov  esi, 10
bm_tl: push esi
  mov  eax, WORLD_ROWS-2
  call RandomRange
  add  eax, 1
  mov  tempDW, eax
  mov  eax, WORLD_COLS-2
  call RandomRange
  add  eax, 1
  mov  ebx, eax
  mov  eax, tempDW
  call getTile
  cmp  eax, TILE_EMPTY
  jne  bm_tskip
  mov  eax, tempDW
  mov  dl,  TILE_TREASURE
  call setTile
bm_tskip:
  pop  esi
  dec  esi
  jnz  bm_tl

  ; Angel (Rare x2)
  mov  esi, 2
bm_al: push esi
  mov  eax, WORLD_ROWS-2
  call RandomRange
  add  eax, 1
  mov  tempDW, eax
  mov  eax, WORLD_COLS-2
  call RandomRange
  add  eax, 1
  mov  ebx, eax
  mov  eax, tempDW
  call getTile
  cmp  eax, TILE_EMPTY
  jne  bm_askip
  mov  eax, tempDW
  mov  dl,  TILE_ANGEL
  call setTile
bm_askip:
  pop  esi
  dec  esi
  jnz  bm_al

  ; Infinite (Very Rare x1)
  mov  esi, 1
bm_il: push esi
  mov  eax, WORLD_ROWS-2
  call RandomRange
  add  eax, 1
  mov  tempDW, eax
  mov  eax, WORLD_COLS-2
  call RandomRange
  add  eax, 1
  mov  ebx, eax
  mov  eax, tempDW
  call getTile
  cmp  eax, TILE_EMPTY
  jne  bm_iskip
  mov  eax, tempDW
  mov  dl,  TILE_INFINITE
  call setTile
bm_iskip:
  pop  esi
  dec  esi
  jnz  bm_il

  ; Redbulls based on difficulty
  mov  esi, cntRedbulls
bm_sl: push esi
  mov  eax, WORLD_ROWS-2
  call RandomRange
  add  eax, 1
  mov  tempDW, eax
  mov  eax, WORLD_COLS-2
  call RandomRange
  add  eax, 1
  mov  ebx, eax
  mov  eax, tempDW
  call getTile
  cmp  eax, TILE_EMPTY
  jne  bm_sskip
  mov  eax, tempDW
  mov  dl,  TILE_STUMBLE
  call setTile
bm_sskip:
  pop  esi
  dec  esi
  jnz  bm_sl

  ; -- Stamp START and HOME last --
  ; Random START (within world but away from edges)
  mov  eax, WORLD_ROWS - 10
  call RandomRange
  add  eax, 5
  mov  startX, eax
  mov  profX, eax
  
  mov  eax, WORLD_COLS - 10
  call RandomRange
  add  eax, 5
  mov  startY, eax
  mov  profY, eax

  ; Random HOME (far from start)
bm_rh:
  mov  eax, WORLD_ROWS - 4
  call RandomRange
  add  eax, 2
  mov  destX, eax
  mov  eax, WORLD_COLS - 4
  call RandomRange
  add  eax, 2
  mov  destY, eax
  
  ; Simple distance check (at least 20 tiles away)
  mov  eax, destX
  sub  eax, startX
  imul eax, eax
  mov  ebx, destY
  sub  ebx, startY
  imul ebx, ebx
  add  eax, ebx
  cmp  eax, 400          ; dist^2 < 20^2
  jl   bm_rh

  ; Clear 2-cell radius around start
  mov  eax, startX
  sub  eax, 2
  mov  tempDW, eax
  mov  ecx, 5
bm_csr: push ecx
  mov  ebx, startY
  sub  ebx, 2
  mov  ecx, 5
bm_csc: push ecx
  mov  eax, tempDW
  mov  dl, TILE_EMPTY
  call setTile
  inc  ebx
  pop  ecx
  loop bm_csc
  inc  tempDW
  pop  ecx
  loop bm_csr

  mov  eax, startX
  mov  ebx, startY
  mov  dl,  TILE_START
  call setTile

  ; Clear around HOME
  mov  eax, destX
  sub  eax, 1
  mov  tempDW, eax
  mov  ecx, 3
bm_chr: push ecx
  mov  ebx, destY
  sub  ebx, 1
  mov  ecx, 3
bm_chc: push ecx
  mov  eax, tempDW
  mov  dl, TILE_EMPTY
  call setTile
  inc  ebx
  pop  ecx
  loop bm_chc
  inc  tempDW
  pop  ecx
  loop bm_chr

  mov  eax, destX
  mov  ebx, destY
  mov  dl,  TILE_HOME
  call setTile

  ; Initialize camera to center on start
  mov  eax, startX
  sub  eax, VIEW_ROWS / 2
  mov  camX, eax
  mov  eax, startY
  sub  eax, VIEW_COLS / 2
  mov  camY, eax
  ; clamp camera
  call clampCamera

  popad
  ret
buildMaze ENDP

; ----------------------------------------------------------
; clampCamera  -- keep camX/camY in world bounds
; ----------------------------------------------------------
clampCamera PROC
  push eax
  push ebx
  ; camX
  mov  eax, camX
  cmp  eax, 0
  jge  cc_x1
  xor  eax, eax
cc_x1:
  mov  ebx, WORLD_ROWS - VIEW_ROWS
  cmp  eax, ebx
  jle  cc_x2
  mov  eax, ebx
cc_x2:
  mov  camX, eax
  
  ; camY
  mov  eax, camY
  cmp  eax, 0
  jge  cc_y1
  xor  eax, eax
cc_y1:
  mov  ebx, WORLD_COLS - VIEW_COLS
  cmp  eax, ebx
  jle  cc_y2
  mov  eax, ebx
cc_y2:
  mov  camY, eax
  pop  ebx
  pop  eax
  ret
clampCamera ENDP

; ----------------------------------------------------------
; renderGrid  -- draw every cell, then professor on top
; ----------------------------------------------------------
renderGrid PROC
  pushad
  mov  lastColor, 0FFFFFFFFh ; Reset color cache
  xor  ebx, ebx              ; display row (0..VIEW_ROWS-1)
rg_rrow:
  cmp  ebx, VIEW_ROWS
  jge  rg_rdone
  
  ; Position cursor at start of row
  mov  dl,  GRID_LEFT
  mov  dh,  bl
  add  dh,  GRID_TOP
  call Gotoxy

  xor  ecx, ecx              ; display col (0..VIEW_COLS-1)
rg_rcol:
  cmp  ecx, VIEW_COLS
  jge  rg_rnextrow
  
  ; World coordinates
  mov  eax, ebx
  add  eax, camX
  mov  esi, ecx
  add  esi, camY
  
  ; Is professor here?
  cmp  eax, profX
  jne  rg_notprof
  cmp  esi, profY
  jne  rg_notprof
  mov  eax, COL_PROF
  cmp  eax, lastColor
  je   rg_skipProfCol
  call SetTextColor
  mov  lastColor, eax
rg_skipProfCol:
  mov  al,  CH_PROF
  call WriteChar
  jmp  rg_rnextcol

rg_notprof:
  ; Get tile from world
  push ebx
  push ecx
  mov  ebx, esi              ; world col
  ; world row is in EAX
  call getTile               ; EAX = tile
  pop  ecx
  pop  ebx
  
  ; Fast lookup and color caching
  and  eax, 0Fh              ; clamp index
  movzx edi, al
  mov  al, [tileChars + edi]
  push eax                   ; save char
  mov  eax, [tileColors + edi*4]
  cmp  eax, lastColor
  je   rg_skipColor
  call SetTextColor
  mov  lastColor, eax
rg_skipColor:
  pop  eax                   ; restore char
  call WriteChar

rg_rnextcol:
  inc  ecx
  jmp  rg_rcol

rg_rnextrow:
  inc  ebx
  jmp  rg_rrow

rg_rdone:
  mov  eax, COL_NORMAL
  call SetTextColor
  popad
  ret
renderGrid ENDP

; ----------------------------------------------------------
; updateHUD  -- print stats row below grid
; ----------------------------------------------------------
updateHUD PROC
  pushad
  ; Header
  mov  dl, DASH_COL
  mov  dh, GRID_TOP
  call Gotoxy
  mov  eax, COL_TITLE
  call SetTextColor
  mov  edx, OFFSET dashTitle
  call WriteString

  ; Prof Name
  mov  dl, DASH_COL
  mov  dh, GRID_TOP + 2
  call Gotoxy
  mov  eax, yellow
  call SetTextColor
  mov  edx, OFFSET profName
  call WriteString

  ; Wallet
  mov  dl, DASH_COL
  mov  dh, GRID_TOP + 4
  call Gotoxy
  mov  eax, lightGray
  call SetTextColor
  mov  edx, OFFSET dashWallet
  call WriteString
  mov  eax, white
  call SetTextColor
  mov  al, '$'
  call WriteChar
  mov  eax, wallet
  call WriteDec

  ; Stamina
  mov  dl, DASH_COL
  mov  dh, GRID_TOP + 5
  call Gotoxy
  mov  eax, lightGray
  call SetTextColor
  mov  edx, OFFSET strStamina
  call WriteString
  mov  eax, white
  call SetTextColor
  mov  eax, stamina
  call WriteDec
  mov  al, '/'
  call WriteChar
  mov  eax, maxStamina
  call WriteDec
  mov  al, ' '
  call WriteChar
  call WriteChar

  ; Key
  mov  dl, DASH_COL
  mov  dh, GRID_TOP + 6
  call Gotoxy
  mov  eax, lightGray
  call SetTextColor
  mov  edx, OFFSET dashKey
  call WriteString
  cmp  hasKey, 1
  jne  uh_nokey
  mov  eax, green
  mov  edx, OFFSET strYes
  jmp  uh_prkey
uh_nokey:
  mov  eax, red
  mov  edx, OFFSET strNo
uh_prkey:
  call SetTextColor
  call WriteString

  ; Steps
  mov  dl, DASH_COL
  mov  dh, GRID_TOP + 7
  call Gotoxy
  mov  eax, lightGray
  call SetTextColor
  mov  edx, OFFSET dashSteps
  call WriteString
  mov  eax, white
  call SetTextColor
  mov  eax, steps
  call WriteDec

  ; Coins
  mov  dl, DASH_COL
  mov  dh, GRID_TOP + 8
  call Gotoxy
  mov  eax, lightGray
  call SetTextColor
  mov  edx, OFFSET dashCoins
  call WriteString
  mov  eax, white
  call SetTextColor
  mov  eax, coins
  call WriteDec

  ; Pos
  mov  dl, DASH_COL
  mov  dh, GRID_TOP + 9
  call Gotoxy
  mov  eax, lightGray
  call SetTextColor
  mov  edx, OFFSET dashPos
  call WriteString
  mov  eax, white
  call SetTextColor
  mov  eax, profX
  call WriteDec
  mov  al, ','
  call WriteChar
  mov  eax, profY
  call WriteDec

  ; Difficulty & Mode
  mov  dl, DASH_COL
  mov  dh, GRID_TOP + 11
  call Gotoxy
  mov  eax, lightGray
  call SetTextColor
  mov  edx, OFFSET dashDiff
  call WriteString
  mov  eax, white
  call SetTextColor
  movzx eax, difficulty
  cmp  eax, 0
  jne  uh_d1
  mov  edx, OFFSET strDiff0
  jmp  uh_dp
uh_d1: cmp eax, 1
  jne  uh_d2
  mov  edx, OFFSET strDiff1
  jmp  uh_dp
uh_d2: mov edx, OFFSET strDiff2
uh_dp:
  call WriteString

  mov  dl, DASH_COL
  mov  dh, GRID_TOP + 12
  call Gotoxy
  mov  eax, lightGray
  call SetTextColor
  mov  edx, OFFSET dashMode
  call WriteString
  mov  eax, white
  call SetTextColor
  cmp  moveMode, 0
  jne  uh_rm
  mov  edx, OFFSET strModeK
  jmp  uh_pm
uh_rm:
  mov  edx, OFFSET strModeR
uh_pm:
  call WriteString

  ; Powerups
  mov  dl, DASH_COL
  mov  dh, GRID_TOP + 12
  call Gotoxy
  mov  eax, lightGray
  call SetTextColor
  mov  edx, OFFSET dashPwr
  call WriteString
  
  cmp  hasAngel, 1
  jne  uh_noA
  mov  eax, lightCyan
  call SetTextColor
  mov  edx, OFFSET strAngel
  call WriteString
  mov  al, ' '
  call WriteChar
uh_noA:
  cmp  isInfinite, 1
  jne  uh_noI
  mov  eax, lightMagenta
  call SetTextColor
  mov  edx, OFFSET strInfinite
  call WriteString
uh_noI:

  ; Event Log
  mov  dl, DASH_COL
  mov  dh, GRID_TOP + 14
  call Gotoxy
  mov  eax, lightCyan
  call SetTextColor
  mov  edx, OFFSET dashEvent
  call WriteString

  mov  dl, DASH_COL
  mov  dh, GRID_TOP + 15
  call Gotoxy
  mov  edx, OFFSET dashLine
  call WriteString

  mov  dl, DASH_COL
  mov  dh, GRID_TOP + 17
  call Gotoxy
  mov  eax, gray
  call SetTextColor
  mov  edx, OFFSET statusBuf2
  call WriteString

  mov  dl, DASH_COL
  mov  dh, GRID_TOP + 18
  call Gotoxy
  mov  eax, lightBlue
  call SetTextColor
  mov  edx, OFFSET statusBuf
  call WriteString

  mov  eax, COL_NORMAL
  call SetTextColor
  popad
  ret
updateHUD ENDP

; (Mini leaderboard removed)

; ----------------------------------------------------------
; drawLeaderboard -- display top 5 scores
; ----------------------------------------------------------
drawLeaderboard PROC
  pushad
  mov  dl, LB_COL
  mov  dh, GRID_TOP
  call Gotoxy
  mov  eax, lightCyan
  call SetTextColor
  mov  edx, OFFSET strLBHdr
  call WriteString
  
  cmp  lbCount, 0
  jne  dl_p1
  mov  dl, LB_COL
  mov  dh, GRID_TOP + 2
  call Gotoxy
  mov  eax, gray
  call SetTextColor
  mov  edx, OFFSET strLBNone
  call WriteString
  jmp  dl_done

dl_p1:
  mov  ecx, lbCount
  cmp  ecx, 5
  jbe  dl_count_ok
  mov  ecx, 0
  mov  lbCount, 0
dl_count_ok:
  mov  esi, 0              ; index
  mov  dh,  GRID_TOP + 17  ; Move it down below the event log
dl_loop:
  push ecx
  mov  dl, LB_COL
  call Gotoxy
  
  ; Rank number
  mov  eax, esi
  inc  eax
  call WriteDec
  mov  al, '.'
  call WriteChar
  mov  al, ' '
  call WriteChar
  
  ; Name
  push esi
  imul esi, 24
  add  esi, OFFSET lbNames
  mov  edx, esi
  call SetTextColor ; uses current eax which is white from somewhere? No.
  mov  eax, white
  call SetTextColor
  call WriteString
  pop  esi
  
  ; Dots for alignment
  mov  al, ' '
  call WriteChar
  
  ; Score
  mov  eax, yellow
  call SetTextColor
  mov  al, '$'
  call WriteChar
  mov  eax, lbScores[esi*4]
  call WriteDec
  
  inc  dh
  inc  esi
  pop  ecx
  loop dl_loop

dl_done:
  popad
  ret
drawLeaderboard ENDP

; ----------------------------------------------------------
; loadLeaderboard -- read from file
; ----------------------------------------------------------
loadLeaderboard PROC
  pushad
  INVOKE CreateFile,
    ADDR lbFileName,
    GENERIC_READ, 0, 0,
    OPEN_EXISTING,
    FILE_ATTRIBUTE_NORMAL, 0
  mov  ebx, eax
  cmp  eax, INVALID_HANDLE_VALUE
  je   ll_done
  
  ; Read lbCount
  INVOKE ReadFile, ebx, ADDR lbCount, 4, ADDR lbPos, 0
  ; Read lbNames
  mov  eax, LB_SIZE
  imul eax, 24
  INVOKE ReadFile, ebx, ADDR lbNames, eax, ADDR lbPos, 0
  ; Read lbScores
  mov  eax, LB_SIZE
  imul eax, 4
  INVOKE ReadFile, ebx, ADDR lbScores, eax, ADDR lbPos, 0
  
  INVOKE CloseHandle, ebx
ll_done:
  popad
  ret
loadLeaderboard ENDP

; ----------------------------------------------------------
; saveLeaderboard -- write to file
; ----------------------------------------------------------
saveLeaderboard PROC
  pushad
  INVOKE CreateFile,
    ADDR lbFileName,
    GENERIC_WRITE, 0, 0,
    CREATE_ALWAYS,
    FILE_ATTRIBUTE_NORMAL, 0
  mov  ebx, eax
  cmp  eax, INVALID_HANDLE_VALUE
  je   ls_done
  
  INVOKE WriteFile, ebx, ADDR lbCount, 4, ADDR lbPos, 0
  mov  eax, LB_SIZE
  imul eax, 24
  INVOKE WriteFile, ebx, ADDR lbNames, eax, ADDR lbPos, 0
  mov  eax, LB_SIZE
  imul eax, 4
  INVOKE WriteFile, ebx, ADDR lbScores, eax, ADDR lbPos, 0
  
  INVOKE CloseHandle, ebx
ls_done:
  popad
  ret
saveLeaderboard ENDP

; ----------------------------------------------------------
; updateLeaderboard -- try to add current score
; ----------------------------------------------------------
updateLeaderboard PROC
  pushad
  mov  eax, wallet
  cmp  eax, 0
  je   ul_done             ; don't record 0 scores
  
  ; Find insertion point
  mov  ecx, 0              ; ecx = current index
ul_find:
  cmp  ecx, lbCount
  jge  ul_insert           ; append if we reach end and room
  mov  edx, lbScores[ecx*4]
  cmp  eax, edx
  jg   ul_insert           ; insert here
  inc  ecx
  cmp  ecx, LB_SIZE
  jl   ul_find
  jmp  ul_done             ; not high enough

ul_insert:
  ; ecx is insertion index
  ; Shift others down
  mov  esi, LB_SIZE
  dec  esi                 ; last index
ul_shift:
  cmp  esi, ecx
  jle  ul_place
  
  ; Shift score
  mov  eax, lbScores[esi*4 - 4]
  mov  lbScores[esi*4], eax
  
  ; Shift name
  push esi
  push ecx
  mov  edi, esi
  imul edi, 24
  add  edi, OFFSET lbNames
  mov  esi, edi
  sub  esi, 24
  mov  ecx, 24
  rep  movsb
  pop  ecx
  pop  esi
  
  dec  esi
  jmp  ul_shift

ul_place:
  ; Place current
  mov  eax, wallet
  mov  lbScores[ecx*4], eax
  
  ; Place name
  imul ecx, 24
  add  ecx, OFFSET lbNames
  mov  edi, ecx
  mov  esi, OFFSET profName
ul_cpn: mov al, [esi]
  mov  [edi], al
  cmp  al, 0
  je   ul_cpndone
  inc  esi
  inc  edi
  jmp  ul_cpn
ul_cpndone:

  inc  lbCount
  cmp  lbCount, LB_SIZE
  jle  ul_save
  mov  lbCount, LB_SIZE

ul_save:
  call saveLeaderboard
ul_done:
  popad
  ret
updateLeaderboard ENDP


; ----------------------------------------------------------
; handleTile  -- process tile at current prof position
; ----------------------------------------------------------
handleTile PROC
  pushad
  mov  eax, profX
  mov  ebx, profY
  call getTile           ; EAX = tile

  ; ---- COIN ----
  cmp  eax, TILE_COIN
  jne  ht_chkTreasure
  add  wallet, 10
  inc  coins
  mov  eax, stamina
  add  eax, 3
  cmp  eax, 100
  jle  ht_cstok
  mov  eax, 100
ht_cstok:
  mov  stamina, eax
  mov  eax, profX
  mov  ebx, profY
  mov  dl,  TILE_EMPTY
  call setTile
  mov  edx, OFFSET msgCoin
  call setStatus
  jmp  ht_done

  ; ---- TREASURE (Redbull XL) ----
ht_chkTreasure:
  cmp  eax, TILE_TREASURE
  jne  ht_chkAngel
  add  wallet, 100
  inc  treasures
  add  coins, 10             ; also give some coins
  mov  eax, stamina
  add  eax, 25
  clampStamina
  mov  eax, profX
  mov  ebx, profY
  mov  dl,  TILE_EMPTY
  call setTile
  ; Key recovery
  cmp  hasKey, 0
  jne  ht_noKeyRecov
  mov  hasKey, 1
  mov  edx, OFFSET msgTreasure
  call setStatus
  
  ; Play Treasure Sound
  push SND_ASYNC OR SND_FILENAME OR SND_NODEFAULT
  push 0
  push OFFSET soundTreasure
  call PlaySoundA
  
  jmp  ht_done
ht_noKeyRecov:
  mov  edx, OFFSET msgTreasure
  call setStatus
  jmp  ht_done

  ; ---- ANGEL ----
ht_chkAngel:
  cmp  eax, TILE_ANGEL
  jne  ht_chkInfinite
  mov  eax, profX
  mov  ebx, profY
  mov  dl,  TILE_EMPTY
  call setTile
  mov  hasAngel, 1
  mov  edx, OFFSET msgAngel
  call setStatus
  jmp  ht_done

  ; ---- INFINITE ----
ht_chkInfinite:
  cmp  eax, TILE_INFINITE
  jne  ht_chkStumble
  mov  eax, profX
  mov  ebx, profY
  mov  dl,  TILE_EMPTY
  call setTile
  mov  isInfinite, 1
  mov  edx, OFFSET msgInfinite
  call setStatus
  jmp  ht_done

  ; ---- STUMBLE ----
ht_chkStumble:
  cmp  eax, TILE_STUMBLE
  jne  ht_chkPit
  mov  eax, profX
  mov  ebx, profY
  mov  dl,  TILE_EMPTY
  call setTile
  ; Stamina -5
  mov  eax, stamina
  sub  eax, 5
  cmp  eax, 0
  jge  ht_stst
  xor  eax, eax
ht_stst:
  mov  stamina, eax
  ; 50% chance to drop key
  cmp  hasKey, 0
  je   ht_keepKey          ; already lost, skip
  mov  eax, 100
  call RandomRange       ; 0..99
  cmp  eax, 50
  jge  ht_keepKey
  ; Drop key
  mov  hasKey, 0
  mov  edx, OFFSET msgStumbLost
  call setStatus
  jmp  ht_done
ht_keepKey:
  mov  edx, OFFSET msgStumbKept
  call setStatus
  jmp  ht_done

  ; ---- PIT ----
ht_chkPit:
  cmp  eax, TILE_PIT
  jne  ht_chkLake
  cmp  hasAngel, 1
  jne  ht_pitDie
  mov  hasAngel, 0
  mov  edx, OFFSET msgAngelSave
  call setStatus
  jmp  ht_done
ht_pitDie:
  mov  outcomeCode, 1
  mov  gameOver, 1
  mov  edx, OFFSET msgPit
  call setStatus
  jmp  ht_done

  ; ---- LAKE ----
ht_chkLake:
  cmp  eax, TILE_LAKE
  jne  ht_chkHome
  cmp  hasAngel, 1
  jne  ht_lakeDie
  mov  hasAngel, 0
  mov  edx, OFFSET msgAngelSave
  call setStatus
  jmp  ht_done
ht_lakeDie:
  mov  outcomeCode, 6
  mov  gameOver, 1
  mov  edx, OFFSET msgLake
  call setStatus
  jmp  ht_done

  ; ---- HOME ----
ht_chkHome:
  cmp  eax, TILE_HOME
  jne  ht_done
  cmp  hasKey, 1
  jne  ht_homeNoKey
  mov  outcomeCode, 2
  mov  gameOver, 1
  mov  edx, OFFSET msgHomeKey
  call setStatus
  jmp  ht_done
ht_homeNoKey:
  mov  outcomeCode, 3
  mov  gameOver, 1
  mov  edx, OFFSET msgHomeNo
  call setStatus

ht_done:
  popad
  ret
handleTile ENDP

; ----------------------------------------------------------
; move  -- DL = direction (DIR_UP/DOWN/LEFT/RIGHT)
; ----------------------------------------------------------
move PROC
  pushad
  movzx eax, dl          ; direction
  ; Compute newRow/newCol
  mov  ebx, profX
  mov  ecx, profY
  cmp  eax, DIR_UP
  jne  mv_chkDown
  dec  ebx
  jmp  mv_checkMove
mv_chkDown:
  cmp  eax, DIR_DOWN
  jne  mv_chkLeft
  inc  ebx
  jmp  mv_checkMove
mv_chkLeft:
  cmp  eax, DIR_LEFT
  jne  mv_chkRight
  dec  ecx
  jmp  mv_checkMove
mv_chkRight:
  inc  ecx
mv_checkMove:
  mov  newRow, ebx
  mov  newCol, ecx
  call canMove
  cmp  eax, 0
  je   mv_blocked
  ; Mark old cell as PATH (unless START)
  mov  eax, profX
  mov  ebx, profY
  call getTile
  cmp  eax, TILE_START
  je   mv_skippath
  mov  eax, profX
  mov  ebx, profY
  mov  dl,  TILE_PATH
  call setTile
mv_skippath:
  ; Move professor
  mov  eax, newRow
  mov  profX, eax
  mov  eax, newCol
  mov  profY, eax
  inc  steps
  
  ; Play Step Sound
  push SND_ASYNC OR SND_FILENAME OR SND_NODEFAULT
  push 0
  push OFFSET soundStep
  call PlaySoundA
  ; Update Camera
  mov  eax, profX
  sub  eax, VIEW_ROWS / 2
  mov  camX, eax
  mov  eax, profY
  sub  eax, VIEW_COLS / 2
  mov  camY, eax
  call clampCamera
  
  ; Stamina -1 (unless infinite)
  cmp  isInfinite, 1
  je   mv_stok
  mov  eax, stamina
  dec  eax
  cmp  eax, 0
  jge  mv_stok
  xor  eax, eax
mv_stok:
  mov  stamina, eax
  call handleTile
  ; Check stamina exhaustion
  cmp  gameOver, 1
  je   mv_done
  cmp  stamina, 0
  jg   mv_chkMaxSteps
  mov  outcomeCode, 4
  mov  gameOver, 1
  mov  edx, OFFSET msgExhausted
  call setStatus
  jmp  mv_done
mv_chkMaxSteps:
  mov  eax, maxSteps
  cmp  eax, 0
  je   mv_done           ; 0 = endless
  cmp  steps, eax
  jl   mv_done
  mov  outcomeCode, 5
  mov  gameOver, 1
  mov  edx, OFFSET msgMaxSteps
  call setStatus
  jmp  mv_done
mv_blocked:
  mov  edx, OFFSET msgWall
  call setStatus
  popad
  xor  eax, eax              ; Return 0
  ret
mv_done:
  popad
  mov  eax, 1                ; Return 1
  ret
move ENDP

; ----------------------------------------------------------
; appendLog  -- append null-terminated string (ESI) to logBuf
; ----------------------------------------------------------
appendLog PROC
  push edi
  push esi
  push ecx
  mov  edi, logPos
  add  edi, OFFSET logBuf
  mov  ecx, 2000
apL_loop: mov  al,  [esi]
  cmp  al,  0
  je   apL_done
  mov  [edi], al
  inc  esi
  inc  edi
  inc  logPos
  loop apL_loop
apL_done:
  pop  ecx
  pop  esi
  pop  edi
  ret
appendLog ENDP

; appendLogNum  -- append decimal number in EAX to logBuf
; Preserves: ESI, EAX.  Trashes: nothing (clean stack).
appendLogNum PROC
  push eax
  push ebx
  push ecx
  push edx
  push esi

  mov  esi, OFFSET logBuf
  add  esi, logPos           ; ESI -> write position in logBuf

  ; Special case: value is 0
  cmp  eax, 0
  jne  anN_start
  mov  BYTE PTR [esi], '0'
  inc  logPos
  jmp  anN_done

  ; Push digits onto stack in reverse (least significant first)
anN_start:
  xor  ecx, ecx             ; ECX = digit count
anN_push:
  xor  edx, edx
  mov  ebx, 10
  div  ebx                  ; EAX = quotient, EDX = remainder
  push edx                  ; push remainder digit (0-9)
  inc  ecx
  cmp  eax, 0
  jne  anN_push

  ; Pop digits from stack into logBuf (now in correct order)
anN_pop:
  pop  edx
  add  dl, '0'              ; convert to ASCII
  mov  [esi], dl
  inc  esi
  inc  logPos
  loop anN_pop

anN_done:
  pop  esi
  pop  edx
  pop  ecx
  pop  ebx
  pop  eax
  ret
appendLogNum ENDP

; ----------------------------------------------------------
; saveLog  -- build and write adventure log to disk
; ----------------------------------------------------------
saveLog PROC
  pushad
  ; Reset log buffer
  mov  logPos, 0
  mov  edi, OFFSET logBuf
  mov  ecx, 2048
  xor  al,  al
  rep  stosb

  mov  esi, OFFSET logHdr
  call appendLog
  ; Professor name
  mov  esi, OFFSET logLblName
  call appendLog
  mov  esi, OFFSET profName
  call appendLog
  mov  esi, OFFSET logCRLF
  call appendLog
  ; Steps
  mov  esi, OFFSET logLblSteps
  call appendLog
  mov  eax, steps
  call appendLogNum
  mov  esi, OFFSET logCRLF
  call appendLog
  ; Wallet
  mov  esi, OFFSET logLblWallet
  call appendLog
  mov  eax, wallet
  call appendLogNum
  mov  esi, OFFSET logCRLF
  call appendLog
  ; Key
  mov  esi, OFFSET logLblKey
  call appendLog
  cmp  hasKey, 1
  jne  sl_lostk
  mov  esi, OFFSET strKeySafe
  jmp  sl_afterlk
sl_lostk:
  mov  esi, OFFSET strKeyLost
sl_afterlk:
  call appendLog
  mov  esi, OFFSET logCRLF
  call appendLog
  ; Coins
  mov  esi, OFFSET logLblCoins
  call appendLog
  mov  eax, coins
  call appendLogNum
  mov  esi, OFFSET logCRLF
  call appendLog
  ; Treasures
  mov  esi, OFFSET logLblTreas
  call appendLog
  mov  eax, treasures
  call appendLogNum
  mov  esi, OFFSET logCRLF
  call appendLog
  ; Outcome
  mov  esi, OFFSET logLblOut
  call appendLog
  movzx eax, outcomeCode
  cmp  eax, 1
  jne  sl_o1a
  mov  esi, OFFSET logOutPit
  jmp  sl_owrt
sl_o1a: cmp eax, 6
  jne  sl_o2
  mov  esi, OFFSET logOutLake
  jmp  sl_owrt
sl_o2: cmp  eax, 2
  jne  sl_o3
  mov  esi, OFFSET logOutWin
  jmp  sl_owrt
sl_o3: cmp  eax, 3
  jne  sl_o4
  mov  esi, OFFSET logOutNoKey
  jmp  sl_owrt
sl_o4: cmp  eax, 4
  jne  sl_o5
  mov  esi, OFFSET logOutExhaust
  jmp  sl_owrt
sl_o5:
  mov  esi, OFFSET logOutMaxStep
sl_owrt:
  call appendLog
  mov  esi, OFFSET logCRLF
  call appendLog
  
  ; The detailed journal is already appended in logBuf via setStatus!
  ; We just close the box.
  mov  esi, OFFSET logEnd
  call appendLog

  ; Write to file
  INVOKE CreateFile,
    ADDR logFileName,
    GENERIC_WRITE, 0, 0,
    CREATE_ALWAYS,
    FILE_ATTRIBUTE_NORMAL, 0
  mov  logFileHnd, eax
  cmp  eax, INVALID_HANDLE_VALUE
  je   sl_saveErr
  INVOKE WriteFile,
    logFileHnd,
    ADDR logBuf,
    logPos,
    ADDR logBytesWr, 0
  INVOKE CloseHandle, logFileHnd
sl_saveErr:
  popad
  ret
saveLog ENDP

; ----------------------------------------------------------
; endGame  -- show outcome banner, save log, wait for key
; ----------------------------------------------------------
; ----------------------------------------------------------
; showStatScreen  -- Pretty end screen with all stats
; ----------------------------------------------------------
showStatScreen PROC
  pushad
  call FlushBuffer
  call ClrScr
  
  ; --- Draw Stat Box Border ---
  mov  eax, lightCyan
  call SetTextColor
  
  ; Top
  mov  dl, 10
  mov  dh, 3
  call Gotoxy
  mov  al, BOX_TL
  call WriteChar
  mov  ecx, 55
ss_b1: mov al, BOX_H
  call WriteChar
  loop ss_b1
  mov  al, BOX_TR
  call WriteChar
  
  ; Sides
  mov  ecx, 14
  mov  dh, 4
ss_s: push ecx
  mov  dl, 10
  call Gotoxy
  mov  al, BOX_V
  call WriteChar
  mov  dl, 65
  call Gotoxy
  mov  al, BOX_V
  call WriteChar
  inc  dh
  pop  ecx
  loop ss_s
  
  ; Bottom
  mov  dl, 10
  mov  dh, 18
  call Gotoxy
  mov  al, BOX_BL
  call WriteChar
  mov  ecx, 55
ss_b2: mov al, BOX_H
  call WriteChar
  loop ss_b2
  mov  al, BOX_BR
  call WriteChar

  ; --- Title ---
  mov  dl, 25
  mov  dh, 4
  call Gotoxy
  mov  eax, yellow
  call SetTextColor
  mov  edx, OFFSET strGameTitle
  call WriteString

  ; --- Stats ---
  ; Row 6: Name
  mov  dl, 15
  mov  dh, 6
  call Gotoxy
  mov  eax, lightCyan
  call SetTextColor
  mov  edx, OFFSET logLblName
  call WriteString
  mov  eax, white
  call SetTextColor
  mov  edx, OFFSET profName
  call WriteString
  
  ; Row 8: Steps
  mov  dl, 15
  mov  dh, 8
  call Gotoxy
  mov  eax, lightCyan
  call SetTextColor
  mov  edx, OFFSET logLblSteps
  call WriteString
  mov  eax, white
  call SetTextColor
  mov  eax, steps
  call WriteDec
  
  ; Row 9: Wallet
  mov  dl, 15
  mov  dh, 9
  call Gotoxy
  mov  eax, lightCyan
  call SetTextColor
  mov  edx, OFFSET logLblWallet
  call WriteString
  mov  eax, white
  mov  eax, wallet
  call WriteDec
  
  ; Row 10: Coins
  mov  dl, 15
  mov  dh, 10
  call Gotoxy
  mov  eax, lightCyan
  call SetTextColor
  mov  edx, OFFSET logLblCoins
  call WriteString
  mov  eax, white
  call SetTextColor
  mov  eax, coins
  call WriteDec
  
  ; Row 11: Treasures
  mov  dl, 15
  mov  dh, 11
  call Gotoxy
  mov  eax, lightCyan
  call SetTextColor
  mov  edx, OFFSET logLblTreas
  call WriteString
  mov  eax, white
  call SetTextColor
  mov  eax, treasures
  call WriteDec

  ; Row 12: Score
  mov  dl, 15
  mov  dh, 12
  call Gotoxy
  mov  eax, yellow
  call SetTextColor
  mov  edx, OFFSET logLblScore
  call WriteString
  mov  eax, white
  mov  eax, wallet
  call WriteDec

  ; Row 13: High Score
  mov  dl, 15
  mov  dh, 13
  call Gotoxy
  mov  eax, lightMagenta
  call SetTextColor
  mov  edx, OFFSET logLblHS
  call WriteString
  mov  eax, white
  mov  eax, highScore
  call WriteDec

  ; --- Outcome ---
  ; Row 15: Outcome Label
  mov  dl, 15
  mov  dh, 15
  call Gotoxy
  mov  eax, yellow
  call SetTextColor
  mov  edx, OFFSET logLblOut
  call WriteString
  
  ; Row 16: Outcome Value
  mov  dl, 17
  mov  dh, 16
  call Gotoxy
  movzx eax, outcomeCode
  cmp  eax, 2
  jne  ss_fail
  mov  eax, lightGreen
  call SetTextColor
  mov  edx, OFFSET logOutWin
  jmp  ss_pr
ss_fail:
  mov  eax, lightRed
  call SetTextColor
  movzx eax, outcomeCode
  cmp  eax, 1
  jne  ss_f1
  mov  edx, OFFSET logOutPit
  jmp  ss_pr
ss_f1: cmp eax, 6
  jne  ss_f2
  mov  edx, OFFSET logOutLake
  jmp  ss_pr
ss_f2: cmp eax, 3
  jne  ss_f3
  mov  edx, OFFSET logOutNoKey
  jmp  ss_pr
ss_f3: cmp eax, 4
  jne  ss_f4
  mov  edx, OFFSET logOutExhaust
  jmp  ss_pr
ss_f4: mov edx, OFFSET logOutMaxStep
ss_pr:
  call WriteString
  
  ; --- Footer ---
  mov  dl, 10
  mov  dh, 19
  call Gotoxy
  mov  eax, gray
  call SetTextColor
  mov  edx, OFFSET strLogSaved
  call WriteString
  ; Exit prompt
  mov  dl, 10
  mov  dh, 20
  call Gotoxy
  mov  eax, lightCyan
  call SetTextColor
  mov  edx, OFFSET strStatOpts
  call WriteString
  
  mov  gameRestart, 0
ss_wait:
  call ReadChar
  cmp  al, 0
  je   ss_wait ; ignore extended keys
  and  al, 0DFh ; uppercase
  cmp  al, 'R'
  je   ss_restart
  cmp  al, 'M'
  je   ss_menu
  cmp  al, 'Q'
  je   ss_quit
  jmp  ss_wait

ss_restart:
  mov  gameRestart, 1
  jmp  ss_done_final
ss_menu:
  mov  gameRestart, 2
  jmp  ss_done_final
ss_quit:
  mov  gameRestart, 0

ss_done_final:
  popad
  ret
showStatScreen ENDP

; ----------------------------------------------------------
; endGame  -- trigger final log and show stat screen
; ----------------------------------------------------------
endGame PROC
  pushad
  
  ; Outcome Sound (Async)
  movzx eax, outcomeCode
  cmp  eax, 2
  je   eg_winSound
  ; Lose sound
  push SND_ASYNC OR SND_FILENAME OR SND_NODEFAULT
  push 0
  push OFFSET soundLose
  call PlaySoundA
  jmp  eg_afterSound
eg_winSound:
  push SND_ASYNC OR SND_FILENAME OR SND_NODEFAULT
  push 0
  push OFFSET soundWin
  call PlaySoundA
eg_afterSound:

  call saveLog
  
  ; Update High Score
  mov  eax, wallet
  cmp  eax, highScore
  jbe  eg_skipHS
  mov  highScore, eax
  ; Save HS
  INVOKE CreateFile, ADDR hsFileName, GENERIC_WRITE, 0, 0, CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, 0
  mov  ebx, eax
  INVOKE WriteFile, ebx, ADDR highScore, 4, ADDR tempDW, 0
  INVOKE CloseHandle, ebx
eg_skipHS:

  call showStatScreen
  popad
  movzx eax, gameRestart
  ret
endGame ENDP


; ----------------------------------------------------------
; drawBorder  -- Draw a CP437 box around the grid area
; ----------------------------------------------------------
drawBorder PROC
  pushad
  mov  eax, COL_BORDER
  call SetTextColor
  
  ; --- Top Row ---
  mov  dl, GRID_LEFT - 1
  mov  dh, GRID_TOP - 1
  call Gotoxy
  mov  al, BOX_TL
  call WriteChar
  
  mov  ecx, VIEW_COLS
db_t: mov al, BOX_H
  call WriteChar
  loop db_t
  
  mov  al, BOX_TR
  call WriteChar

  ; --- Side Columns ---
  mov  ecx, VIEW_ROWS
  mov  dh, GRID_TOP
db_s:
  mov  dl, GRID_LEFT - 1
  call Gotoxy
  mov  al, BOX_V
  call WriteChar
  
  mov  dl, GRID_LEFT + VIEW_COLS
  call Gotoxy
  mov  al, BOX_V
  call WriteChar
  
  inc  dh
  loop db_s

  ; --- Bottom Row ---
  mov  dl, GRID_LEFT - 1
  mov  dh, GRID_TOP + VIEW_ROWS
  call Gotoxy
  mov  al, BOX_BL
  call WriteChar
  
  mov  ecx, VIEW_COLS
db_b: mov al, BOX_H
  call WriteChar
  loop db_b
  
  mov  al, BOX_BR
  call WriteChar

  popad
  ret
drawBorder ENDP

; ----------------------------------------------------------
; showSplashScreen  -- Pretty splash screen
; ----------------------------------------------------------
showSplashScreen PROC
  pushad
  INVOKE SetConsoleTitle, ADDR strGameTitle
  call ClrScr
  
  ; Initialize coordinates in EDX (DH=row, DL=col)
  mov  dh, 2
  mov  dl, 5
  
  ; Title Art (Cyan)
  mov  eax, lightCyan
  call SetTextColor
  
  call Gotoxy
  push edx
  mov  edx, OFFSET strAscii1
  call WriteString
  pop  edx
  
  inc  dh
  call Gotoxy
  push edx
  mov  edx, OFFSET strAscii2
  call WriteString
  pop  edx
  
  inc  dh
  call Gotoxy
  push edx
  mov  edx, OFFSET strAscii3
  call WriteString
  pop  edx
  
  inc  dh
  call Gotoxy
  push edx
  mov  edx, OFFSET strAscii4
  call WriteString
  pop  edx
  
  inc  dh
  call Gotoxy
  push edx
  mov  edx, OFFSET strAscii5
  call WriteString
  pop  edx
  
  ; Separator (Green)
  add  dh, 2
  call Gotoxy
  mov  eax, green
  call SetTextColor
  push edx
  mov  edx, OFFSET strSplashSep
  call WriteString
  pop  edx
  
  ; Description
  add  dh, 1
  call Gotoxy
  mov  eax, yellow
  call SetTextColor
  push edx
  mov  edx, OFFSET strDescHdr
  call WriteString
  pop  edx
  
  add  dh, 1
  call Gotoxy
  mov  eax, white
  call SetTextColor
  push edx
  mov  edx, OFFSET strDescLine1
  call WriteString
  pop  edx
  
  add  dh, 1
  call Gotoxy
  push edx
  mov  edx, OFFSET strDescLine2
  call WriteString
  pop  edx
  
  ; Status
  add  dh, 2
  call Gotoxy
  mov  eax, yellow
  call SetTextColor
  push edx
  mov  edx, OFFSET strStatusHdr
  call WriteString
  pop  edx
  
  add  dh, 1
  call Gotoxy
  mov  eax, white
  call SetTextColor
  push edx
  mov  edx, OFFSET strState
  call WriteString
  pop  edx
  
  add  dh, 1
  call Gotoxy
  push edx
  mov  edx, OFFSET strDest
  call WriteString
  pop  edx
  
  add  dh, 1
  call Gotoxy
  push edx
  mov  edx, OFFSET strDist
  call WriteString
  pop  edx
  
  ; Bottom separator
  add  dh, 2
  call Gotoxy
  mov  eax, green
  call SetTextColor
  push edx
  mov  edx, OFFSET strSplashSep
  call WriteString
  pop  edx
  
  ; Prompt
  add  dh, 2
  call Gotoxy
  mov  eax, lightMagenta
  call SetTextColor
  push edx
  mov  edx, OFFSET strPressAny
  call WriteString
  pop  edx

  call ReadChar
  ; Any key prompt
  add  dh, 2
  mov  dl, 15
  call Gotoxy
  mov  eax, yellow
  call SetTextColor
  mov  edx, OFFSET strAnyKey
  call WriteString
  call ReadChar

  popad
  ret
showSplashScreen ENDP

; ----------------------------------------------------------
; drawLeaderboard -- show top scores on right of config screen
; ----------------------------------------------------------
drawLBConfig PROC
  pushad
  ; Header
  mov  dl, 65
  mov  dh, 4
  call Gotoxy
  mov  eax, yellow
  call SetTextColor
  mov  edx, OFFSET strLBHdr
  call WriteString
  
  mov  dl, 65
  mov  dh, 5
  call Gotoxy
  mov  edx, OFFSET dashLine
  call WriteString
  
  cmp  lbCount, 0
  je   lb_empty
  
  mov  ecx, lbCount
  mov  esi, 0
lb_loop:
  push ecx
  mov  dl, 65
  mov  dh, 6
  mov  eax, esi
  add  dh, al
  call Gotoxy
  
  ; Name
  mov  eax, lightGray
  call SetTextColor
  mov  ebx, esi
  imul ebx, 24
  add  ebx, OFFSET lbNames
  mov  edx, ebx
  call WriteString
  
  ; Score
  mov  dl, 88
  call Gotoxy
  mov  eax, yellow
  call SetTextColor
  mov  al, '$'
  call WriteChar
  mov  eax, white
  call SetTextColor
  mov  eax, lbScores[esi*4]
  call WriteDec
  
  pop  ecx
  inc  esi
  loop lb_loop
  jmp  lb_done

lb_empty:
  mov  dl, 65
  mov  dh, 7
  call Gotoxy
  mov  edx, OFFSET strLBNone
  call WriteString

lb_done:
  popad
  ret
drawLBConfig ENDP

; ----------------------------------------------------------
; showConfigScreen  -- centered config screen with inputs
; ----------------------------------------------------------
showConfigScreen PROC
  pushad
  call ClrScr
  call drawLBConfig
  
  ; Draw big title box
  mov  eax, lightCyan
  call SetTextColor
  mov  dl, 10
  mov  dh, 2
  call Gotoxy
  mov  al, BOX_TL
  call WriteChar
  mov  ecx, 40
st_t1: mov al, BOX_H
  call WriteChar
  loop st_t1
  mov  al, BOX_TR
  call WriteChar

  mov  dl, 10
  mov  dh, 3
  call Gotoxy
  mov  al, BOX_V
  call WriteChar
  mov  eax, yellow
  call SetTextColor
  mov  edx, OFFSET strConfigHdr
  call WriteString
  mov  eax, lightCyan
  call SetTextColor
  mov  al, BOX_V
  call WriteChar

  mov  dl, 10
  mov  dh, 4
  call Gotoxy
  mov  al, BOX_BL
  call WriteChar
  mov  ecx, 40
st_b1: mov al, BOX_H
  call WriteChar
  loop st_b1
  mov  al, BOX_BR
  call WriteChar

  ; Input section
  mov  eax, white
  call SetTextColor
  mov  dl, 12
  mov  dh, 7
  call Gotoxy
  mov  edx, OFFSET strName
  call WriteString
  
  mov  eax, yellow
  call SetTextColor
  mov  edx, OFFSET profName
  mov  ecx, 31
  call ReadString

  mov  eax, white
  call SetTextColor
  mov  dl, 12
  mov  dh, 9
  call Gotoxy
  mov  edx, OFFSET strMode
  call WriteString
  call ReadChar
  cmp  al, 'r'
  je   st_sr
  cmp  al, 'R'
  je   st_sr
  mov  moveMode, 0
  jmp  st_next1
st_sr:
  mov  moveMode, 1
st_next1:
  call CrLf

  mov  eax, white
  call SetTextColor
  mov  dl, 12
  mov  dh, 11
  call Gotoxy
  mov  edx, OFFSET strDiff
  call WriteString
  call ReadChar
  sub  al, '0'
  cmp  al, 1
  jb   st_defD
  cmp  al, 3
  ja   st_defD
  mov  difficulty, al
  jmp  st_nextD
st_defD:
  mov  difficulty, 2
st_nextD:
  call CrLf

  mov  eax, white
  call SetTextColor
  mov  dl, 12
  mov  dh, 13
  call Gotoxy
  mov  edx, OFFSET strMaxSteps
  call WriteString
  call ReadDec
  mov  maxSteps, eax

  ; Final instructions
  mov  eax, green
  call SetTextColor
  mov  dl, 12
  mov  dh, 15
  call Gotoxy
  mov  edx, OFFSET strPressKey
  call WriteString
  call ReadChar

  popad
  ret
showConfigScreen ENDP

; ----------------------------------------------------------
; FlushBuffer  -- clear keyboard buffer
; ----------------------------------------------------------
FlushBuffer PROC
fb_loop:
  call ReadKey
  jz   fb_done
  jmp  fb_loop
fb_done:
  ret
FlushBuffer ENDP

; ----------------------------------------------------------
; resetGameState -- wipe all variables for a fresh session
; ----------------------------------------------------------
resetGameState PROC
  pushad
  mov  gameOver, 0
  mov  outcomeCode, 0
  mov  steps, 0
  mov  wallet, 0
  mov  coins, 0
  mov  treasures, 0
  mov  hasKey, 1
  
  ; Status message buffers
  mov  edi, OFFSET statusBuf
  mov  ecx, 38
  mov  al, ' '
  rep  stosb
  mov  edi, OFFSET statusBuf2
  mov  ecx, 38
  rep  stosb
  mov  edi, OFFSET statusBuf3
  mov  ecx, 38
  rep  stosb
  popad
  ret
resetGameState ENDP


; ----------------------------------------------------------
; main  -- entry point: setup screen, game loop
; ----------------------------------------------------------
main PROC
  call resetGameState
  call Randomize
  
  ; Load High Score
  INVOKE CreateFile, ADDR hsFileName, GENERIC_READ, 0, 0, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, 0
  .if eax != INVALID_HANDLE_VALUE
    mov ebx, eax
    INVOKE ReadFile, ebx, ADDR highScore, 4, ADDR tempDW, 0
    INVOKE CloseHandle, ebx
  .endif
  call loadLeaderboard
  
  ; Start Background Music immediately
  INVOKE mciSendStringA, ADDR mciClose, 0, 0, 0
  INVOKE mciSendStringA, ADDR mciOpen, 0, 0, 0
  INVOKE mciSendStringA, ADDR mciPlay, 0, 0, 0

  ; Console Setup
  mov  edx, OFFSET strTitleText
  call SetConsoleTitle
  
  ; Force Console Size (Width=110, Height=40)
  INVOKE GetStdHandle, STD_OUTPUT_HANDLE
  mov  ebx, eax
  ; Buffer Size
  mov  eax, 0028006Eh ; 40 rows (0028h), 110 cols (006Eh)
  push eax
  push ebx
  call SetConsoleScreenBufferSize
  
  ; Window Size
  sub  esp, 16 ; SMALL_RECT
  mov  WORD PTR [esp], 0 ; Left
  mov  WORD PTR [esp+2], 0 ; Top
  mov  WORD PTR [esp+4], 109 ; Right
  mov  WORD PTR [esp+6], 39 ; Bottom
  push esp
  push 1 ; TRUE
  push ebx
  call SetConsoleWindowInfo
  add  esp, 16

  ; Hide Cursor
  sub  esp, 8 ; CONSOLE_CURSOR_INFO
  mov  DWORD PTR [esp], 1 ; size
  mov  DWORD PTR [esp+4], 0 ; visible=FALSE
  push esp
  push ebx
  call SetConsoleCursorInfo
  add  esp, 8

  ; Clear and force initial render
  call ClrScr
  
  ; Start Sound (Async so it doesn't block loading)
  push SND_ASYNC OR SND_FILENAME OR SND_NODEFAULT
  push 0
  push OFFSET soundStart
  call PlaySoundA

  ; ---- Title / setup screens ----
  call showSplashScreen
  call showConfigScreen

mn_rebuild:
  ; Start Background Music loop (if not already playing)
  INVOKE mciSendStringA, ADDR mciPlay, 0, 0, 0

  ; Build and render initial maze
  call buildMaze
  call ClrScr
  call drawBorder
  
  ; Initial status: "Name starts adventure!"
  ; We'll reuse statusBuf as a temporary workspace
  mov  edi, OFFSET statusBuf
  mov  esi, OFFSET profName
mn_cp1: mov al, [esi]
  mov  [edi], al
  inc  esi
  inc  edi
  cmp  al, 0
  jne  mn_cp1
  dec  edi               ; back up over null
  mov  esi, OFFSET msgStartSuffix
mn_cp2: mov al, [esi]
  mov  [edi], al
  inc  esi
  inc  edi
  cmp  al, 0
  jne  mn_cp2
  
  mov  edx, OFFSET statusBuf
  call setStatus         ; This will shift it into the scrolling log properly
  
  ; INITIAL RENDER (Prevents black screen before first keypress)
  call FlushBuffer
  call renderGrid
  call updateHUD
  
  ; ---- UNIFIED GAME LOOP ----
  ; ---- GAME LOOP ----
mn_gameLoop:
  cmp  gameOver, 1
  je   mn_gameEnd

  cmp  moveMode, 1
  je   mn_randWalk

  ; ---- KEYBOARD MODE (Blocking) ----
  call ReadChar
  cmp  al, 'q'
  je   mn_quit
  cmp  al, 'Q'
  je   mn_quit
  cmp  al, 'r'
  je   mn_restart
  cmp  al, 'R'
  je   mn_restart
  
  ; WASD
  mov  dl, 0FFh
  cmp  al, 'w'
  je   mn_kU
  cmp  al, 'W'
  je   mn_kU
  cmp  al, 's'
  je   mn_kD
  cmp  al, 'S'
  je   mn_kD
  cmp  al, 'a'
  je   mn_kL
  cmp  al, 'A'
  je   mn_kL
  cmp  al, 'd'
  je   mn_kR
  cmp  al, 'D'
  je   mn_kR
  
  ; Arrows (ReadChar returns 0 then scan code)
  cmp  al, 0
  jne  mn_kDone
  call ReadChar
  cmp  al, 72
  je   mn_kU
  cmp  al, 80
  je   mn_kD
  cmp  al, 75
  je   mn_kL
  cmp  al, 77
  je   mn_kR
  jmp  mn_gameLoop

mn_kU: mov dl, DIR_UP
     jmp mn_kDone
mn_kD: mov dl, DIR_DOWN
     jmp mn_kDone
mn_kL: mov dl, DIR_LEFT
     jmp mn_kDone
mn_kR: mov dl, DIR_RIGHT

mn_kDone:
  cmp  dl, 0FFh
  je   mn_gameLoop
  call move
  call renderGrid
  call updateHUD
  jmp  mn_gameLoop

  ; ---- RANDOM WALK MODE (Momentum-Based) ----
mn_randWalk:
  cmp  gameOver, 1
  je   mn_gameEnd

  ; 1. Biased direction: 60% continue same dir, 40% pick new
  mov  eax, 10
  call RandomRange          ; 0-9
  cmp  eax, 6               ; < 6 means continue same direction
  jl   mn_rwUseLast

  ; Pick a completely new random direction
  mov  eax, 4
  call RandomRange
  mov  lastDir, eax
  jmp  mn_rwTryMove

mn_rwUseLast:
  mov  eax, lastDir         ; reuse last direction for momentum

mn_rwTryMove:
  mov  dl, al
  call move
  cmp  eax, 1
  je   mn_rwMoved
  
  ; Blocked — force a new random direction
  mov  eax, 4
  call RandomRange
  mov  lastDir, eax
  mov  dl, al
  call move
  cmp  eax, 1
  jne  mn_rwForceNew        ; still blocked, try remaining dirs
  jmp  mn_rwMoved

mn_rwForceNew:
  ; Try all 4 directions in order until one works
  mov  dl, DIR_UP
  call move
  cmp  eax, 1
  je   mn_rwMoved
  mov  dl, DIR_RIGHT
  call move
  cmp  eax, 1
  je   mn_rwMoved
  mov  dl, DIR_DOWN
  call move
  cmp  eax, 1
  je   mn_rwMoved
  mov  dl, DIR_LEFT
  call move
  ; whether this worked or not, continue

mn_rwMoved:
  ; 2. Successfully moved — render and delay
  call renderGrid
  call updateHUD
  mov  eax, gameSpeed
  call Delay

  ; 3. Check for interrupt keys
  call ReadKey
  jz   mn_randWalk       ; No key, keep walking
  
  cmp  al, 'q'
  je   mn_quit
  cmp  al, 'Q'
  je   mn_quit
  cmp  al, 'r'
  je   mn_restart
  cmp  al, 'R'
  je   mn_restart
  cmp  al, 'p'
  je   mn_pause
  cmp  al, 'P'
  je   mn_pause
  
  jmp  mn_randWalk

mn_pause:
  call ReadChar
  jmp  mn_gameLoop

mn_quit:
  mov  outcomeCode, 0
  mov  gameOver, 1
  jmp  mn_gameEnd

mn_restart:
  call resetGameState
  
  ; Reset Position to start
  mov  eax, startX
  mov  profX, eax
  mov  eax, startY
  mov  profY, eax
  
  ; Reset Stamina to max
  mov  eax, maxStamina
  mov  stamina, eax

  jmp  mn_rebuild             ; bypass splash/config on restart
mn_gameEnd:
  call endGame
  cmp  eax, 1
  je   mn_restart
  cmp  eax, 2
  je   main             ; Back to Title/Setup
  exit
main ENDP
END main
