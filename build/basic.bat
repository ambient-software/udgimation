REM build .tap file from interim BASIC file
..\tools\zmakebas -l -a @begin -o udgimation.tap build.zxb
del build.zxb
REM convert the .tap file to .bas that can be optimised with zxbasicus
..\tools\zxbasicus\zxbasicus -a -i udgimation.tap
del udgimation_0.info
del udgimation_0.lst
REM create optimised .bas file
..\tools\zxbasicus\zxbasicus -t --alloptim -i udgimation_0.bas -o ..\udgimation.zxb
del udgimation_0.bas
REM create output .tap file from .bas file
del udgimation.tap
..\tools\zxbasicus\zxbasicus -s --line 10 --progname udgimation -i ..\udgimation.zxb -o basic.tap

REM catenate basic and asm tap files
type basic.tap code.tap > ..\udgimation.tap
del basic.tap
del code.tap