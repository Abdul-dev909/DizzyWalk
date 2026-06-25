; ============================================================
;  DizzyWalk.inc  -  Constants, Structs & Macros
;  Include AFTER Irvine32.inc in DizzyWalk.asm
;  COAL Semester Project  -  Spring 2026
; ============================================================

; -------- WORLD DIMENSIONS --------
WORLD_ROWS  EQU 40
WORLD_COLS  EQU 100
WORLD_SIZE  EQU 4000

; -------- DISPLAY LAYOUT --------
VIEW_ROWS   EQU 21
VIEW_COLS   EQU 61
ROWS        EQU VIEW_ROWS
COLS        EQU VIEW_COLS

; -------- DISPLAY LAYOUT --------
GRID_LEFT   EQU 2
GRID_TOP    EQU 2
DASH_COL    EQU (GRID_LEFT + VIEW_COLS + 4)

; -------- TILE TYPE CODES --------
TILE_EMPTY    EQU 0
TILE_WALL     EQU 1
TILE_LAKE     EQU 2
TILE_PIT      EQU 3
TILE_COIN     EQU 4
TILE_TREASURE EQU 5
TILE_STUMBLE  EQU 6
TILE_HOME     EQU 7
TILE_START    EQU 8
TILE_PATH     EQU 9
TILE_ANGEL    EQU 10
TILE_INFINITE EQU 11

; -------- DIRECTION CODES --------
DIR_UP    EQU 0
DIR_DOWN  EQU 1
DIR_LEFT  EQU 2
DIR_RIGHT EQU 3

; -------- HUD ROW POSITIONS --------
HUD_ROW   EQU (GRID_TOP + ROWS + 1)
STAT_ROW  EQU (HUD_ROW + 4)
CTRL_ROW  EQU (STAT_ROW + 1)

; -------- OUTCOME CODES --------
OUT_QUIT    EQU 0
OUT_PIT     EQU 1
OUT_WIN     EQU 2
OUT_NOKEY   EQU 3
OUT_EXHAUST EQU 4
OUT_MAXSTEP EQU 5
OUT_LAKE    EQU 6

; -------- COLOUR (fg + bg*16) --------
COL_NORMAL   EQU white
COL_BORDER   EQU lightCyan
COL_TITLE    EQU yellow
COL_EMPTY    EQU gray
COL_WALL     EQU (white + 8*16)
COL_LAKE     EQU (lightCyan + 1*16)
COL_PIT      EQU (lightRed)
COL_COIN     EQU yellow
COL_TREASURE EQU lightMagenta
COL_STUMBLE  EQU (red + 6*16)
COL_HOME     EQU (white + 2*16)
COL_START    EQU (white + 5*16)
COL_PATH     EQU lightBlue
COL_ANGEL    EQU (white + 11*16) ; Cyan bg
COL_INFINITE EQU (white + 13*16) ; Pink bg
COL_PROF     EQU (yellow + 4*16)
COL_HUD      EQU yellow
COL_HUD_LBL  EQU lightGray
COL_HUD_VAL  EQU white

; -------- BOX-DRAWING (CP437) --------
BOX_TL      EQU 201
BOX_TR      EQU 187
BOX_BL      EQU 200
BOX_BR      EQU 188
BOX_H       EQU 205
BOX_V       EQU 186
BOX_STL     EQU 218
BOX_STR     EQU 191
BOX_SBL     EQU 192
BOX_SBR     EQU 217
BOX_SH      EQU 196
BOX_SV      EQU 179

; -------- TILE CHARACTERS (CP437) --------
CH_PROF     EQU 2
CH_WALL     EQU 178
CH_LAKE     EQU 247
CH_PIT      EQU 4
CH_COIN     EQU 15
CH_TREAS    EQU 3
CH_STUMB    EQU 33
CH_HOME     EQU 127
CH_START    EQU 1
CH_PATH     EQU 176
CH_ANGEL    EQU 224
CH_INFINITE EQU 236
CH_EMPTY    EQU 250

; -------- MACROS --------
printAt MACRO col, row, colorConst, strOffset
  push eax
  push edx
  mov  dl, col
  mov  dh, row
  call Gotoxy
  mov  eax, colorConst
  call SetTextColor
  mov  edx, OFFSET strOffset
  call WriteString
  pop  edx
  pop  eax
ENDM

resetColor MACRO
  push eax
  mov  eax, COL_NORMAL
  call SetTextColor
  pop  eax
ENDM

clampStamina MACRO
  LOCAL _clampHi, _clampDone
  cmp  eax, 100
  jle  _clampHi
  mov  eax, 100
_clampHi:
  cmp  eax, 0
  jge  _clampDone
  xor  eax, eax
_clampDone:
  mov  stamina, eax
ENDM
