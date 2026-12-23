REM assemble gfx routine
..\tools\pasmo --tap ..\src\gfx.asm code.tap

REM convert spritesheet into defb
..\tools\png2defb\png2defb ..\res\spritesheet_16x16_5frames.png udgs.asm

REM assemble udgs into hex listing
..\tools\pasmo.exe --hex udgs.asm udgs.hex

REM convert hex listing into BASIC DATA statements
powershell -File hex2udgs.ps1 udgs.hex > udgs.zxb

REM create catenated BASIC file
type ..\src\main.zxb udgs.zxb > build.zxb

REM delete interim files from build dir (apart from build.zxb used in next step)
del *.asm
del *.hex
del udgs.zxb