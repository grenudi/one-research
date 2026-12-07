#ifdef ___LINKER_INFO
; File: "add.c", produced by Gambit v4.9.5
(
409005
(C)
"add"
("add")
()
(("add"))
( #|*/"*/"symbols|#
"add"
"add#"
) #|*/"*/"symbols|#
( #|*/"*/"keywords|#
) #|*/"*/"keywords|#
( #|*/"*/"globals-s-d|#
"add#"
) #|*/"*/"globals-s-d|#
( #|*/"*/"globals-s-nd|#
"add"
) #|*/"*/"globals-s-nd|#
( #|*/"*/"globals-ns|#
"+"
) #|*/"*/"globals-ns|#
( #|*/"*/"meta-info|#
) #|*/"*/"meta-info|#
)
#else
#define ___VERSION 409005
#define ___MODULE_NAME "add"
#define ___LINKER_ID ___LNK_add
#define ___MH_PROC ___H_add
#define ___SCRIPT_LINE 0
#define ___SYMCOUNT 2
#define ___GLOCOUNT 3
#define ___SUPCOUNT 2
#define ___SUBCOUNT 3
#define ___LBLCOUNT 8
#define ___MODDESCR ___REF_SUB(0)
#include "gambit.h"

___NEED_SYM(___S_add)
___NEED_SYM(___S_add_23_)

___NEED_GLO(___G__2b_)
___NEED_GLO(___G_add)
___NEED_GLO(___G_add_23_)

___BEGIN_SYM
___DEF_SYM(0,___S_add,"add")
___DEF_SYM(1,___S_add_23_,"add#")
___END_SYM

#define ___SYM_add ___SYM(0,___S_add)
#define ___SYM_add_23_ ___SYM(1,___S_add_23_)

___BEGIN_GLO
___DEF_GLO(0,"add")
___DEF_GLO(1,"add#")
___DEF_GLO(2,"+")
___END_GLO

#define ___GLO_add ___GLO(0,___G_add)
#define ___PRM_add ___PRM(0,___G_add)
#define ___GLO_add_23_ ___GLO(1,___G_add_23_)
#define ___PRM_add_23_ ___PRM(1,___G_add_23_)
#define ___GLO__2b_ ___GLO(2,___G__2b_)
#define ___PRM__2b_ ___PRM(2,___G__2b_)

___DEF_SUB_VEC(___X0,6UL)
               ___VEC1(___REF_SUB(1))
               ___VEC1(___REF_SUB(2))
               ___VEC1(___REF_NUL)
               ___VEC1(___REF_FIX(1))
               ___VEC1(___REF_PRC(1))
               ___VEC1(___REF_FAL)
               ___VEC0
___DEF_SUB_VEC(___X1,1UL)
               ___VEC1(___REF_SYM(0,___S_add))
               ___VEC0
___DEF_SUB_VEC(___X2,0UL)
               ___VEC0

___BEGIN_SUB
 ___DEF_SUB(___X0)
,___DEF_SUB(___X1)
,___DEF_SUB(___X2)
___END_SUB



#undef ___MD_ALL
#define ___MD_ALL ___D_HEAP ___D_FP ___D_R0 ___D_R1 ___D_R2 ___D_R3 ___D_R4 ___D_F64(___F64V1) ___D_F64( \
___F64V2) ___D_F64(___F64V3)
#undef ___MR_ALL
#define ___MR_ALL ___R_HEAP ___R_FP ___R_R0 ___R_R1 ___R_R2 ___R_R3 ___R_R4
#undef ___MW_ALL
#define ___MW_ALL ___W_HEAP ___W_R1 ___W_R3 ___W_R4
___BEGIN_M_COD
___BEGIN_M_HLBL
___DEF_M_HLBL_INTRO
___DEF_M_HLBL(___L0_add_23_)
___DEF_M_HLBL_INTRO
___DEF_M_HLBL(___L0_add)
___DEF_M_HLBL(___L1_add)
___DEF_M_HLBL(___L2_add)
___DEF_M_HLBL(___L3_add)
___DEF_M_HLBL(___L4_add)
___END_M_HLBL

___BEGIN_M_SW

#undef ___PH_PROC
#define ___PH_PROC ___H_add_23_
#undef ___PH_LBL0
#define ___PH_LBL0 1
#undef ___PD_ALL
#define ___PD_ALL ___D_R0 ___D_R1
#undef ___PR_ALL
#define ___PR_ALL ___R_R0 ___R_R1
#undef ___PW_ALL
#define ___PW_ALL ___W_R1
___BEGIN_P_COD
___BEGIN_P_HLBL
___DEF_P_HLBL_INTRO
___DEF_P_HLBL(___L0_add_23_)
___END_P_HLBL
___BEGIN_P_SW
___DEF_SLBL(0,___L0_add_23_)
   ___IF_NARGS_EQ(0,___NOTHING)
   ___WRONG_NARGS(0,0,0,0)
___DEF_GLBL(___L_add_23_)
   ___SET_GLO(0,___G_add,___PRC(3))
   ___SET_R1(___VOID)
   ___JUMPRET(___R0)
___END_P_SW
___END_P_COD

#undef ___PH_PROC
#define ___PH_PROC ___H_add
#undef ___PH_LBL0
#define ___PH_LBL0 3
#undef ___PD_ALL
#define ___PD_ALL ___D_HEAP ___D_FP ___D_R0 ___D_R1 ___D_R2 ___D_R3 ___D_R4 ___D_F64(___F64V1) ___D_F64( \
___F64V2) ___D_F64(___F64V3)
#undef ___PR_ALL
#define ___PR_ALL ___R_HEAP ___R_FP ___R_R0 ___R_R1 ___R_R2 ___R_R3 ___R_R4
#undef ___PW_ALL
#define ___PW_ALL ___W_HEAP ___W_R1 ___W_R3 ___W_R4
___BEGIN_P_COD
___BEGIN_P_HLBL
___DEF_P_HLBL_INTRO
___DEF_P_HLBL(___L0_add)
___DEF_P_HLBL(___L1_add)
___DEF_P_HLBL(___L2_add)
___DEF_P_HLBL(___L3_add)
___DEF_P_HLBL(___L4_add)
___END_P_HLBL
___BEGIN_P_SW
___DEF_SLBL(0,___L0_add)
   ___IF_NARGS_EQ(2,___NOTHING)
   ___WRONG_NARGS(0,2,0,0)
___DEF_GLBL(___L_add)
   ___IF(___NOT(___EQP(___GLO__2b_,___PRM__2b_)))
   ___GOTO(___L5_add)
   ___END_IF
   ___IF(___FIXNUMP(___R2))
   ___GOTO(___L6_add)
   ___END_IF
   ___GOTO(___L7_add)
___DEF_GLBL(___L5_add)
   ___POLL(1)
___DEF_SLBL(1,___L1_add)
   ___GOTO(___L18_add)
___DEF_GLBL(___L6_add)
   ___IF(___FIXNUMP(___R1))
   ___GOTO(___L8_add)
   ___END_IF
   ___GOTO(___L9_add)
___DEF_GLBL(___L7_add)
   ___GOTO(___L10_add)
___DEF_GLBL(___L8_add)
   ___IF(___FIXADDP_NOTFALSEP(___R3,___R1,___R2))
   ___GOTO(___L11_add)
   ___END_IF
   ___SET_R3(___FAL)
   ___GOTO(___L12_add)
___DEF_GLBL(___L9_add)
___DEF_GLBL(___L10_add)
   ___IF(___FLONUMP(___R2))
   ___GOTO(___L13_add)
   ___END_IF
   ___GOTO(___L14_add)
___DEF_GLBL(___L11_add)
   ___SET_R1(___R3)
   ___JUMPRET(___R0)
___DEF_GLBL(___L12_add)
   ___POLL(2)
___DEF_SLBL(2,___L2_add)
   ___JUMPGLOSAFE(___SET_NARGS(2),2,___G__2b_)
___DEF_GLBL(___L13_add)
   ___IF(___FLONUMP(___R1))
   ___GOTO(___L15_add)
   ___END_IF
   ___GOTO(___L16_add)
___DEF_GLBL(___L14_add)
   ___GOTO(___L17_add)
___DEF_GLBL(___L15_add)
   ___SET_F64(___F64V1,___F64UNBOX(___R1))
   ___SET_F64(___F64V2,___F64UNBOX(___R2))
   ___SET_F64(___F64V3,___F64ADD(___F64V1,___F64V2))
   ___SET_R1(___F64BOX(___F64V3))
   ___CHECK_HEAP(3,4096)
___DEF_SLBL(3,___L3_add)
   ___JUMPRET(___R0)
___DEF_GLBL(___L16_add)
___DEF_GLBL(___L17_add)
   ___POLL(4)
___DEF_SLBL(4,___L4_add)
   ___JUMPGLOSAFE(___SET_NARGS(2),2,___G__2b_)
___DEF_GLBL(___L18_add)
   ___JUMPGLOSAFE(___SET_NARGS(2),2,___G__2b_)
___END_P_SW
___END_P_COD

___END_M_SW
___END_M_COD

___BEGIN_LBL
 ___DEF_LBL_INTRO(___H_add_23_,___REF_SYM(1,___S_add_23_),___REF_FAL,1,0)
,___DEF_LBL_PROC(___H_add_23_,0,-1)
,___DEF_LBL_INTRO(___H_add,___REF_FAL,___REF_FAL,5,0)
,___DEF_LBL_PROC(___H_add,2,-1)
,___DEF_LBL_RET(___H_add,___IFD(___RETI,0,0,0x3fL))
,___DEF_LBL_RET(___H_add,___IFD(___RETI,0,0,0x3fL))
,___DEF_LBL_RET(___H_add,___IFD(___RETI,0,0,0x3fL))
,___DEF_LBL_RET(___H_add,___IFD(___RETI,0,0,0x3fL))
___END_LBL

___BEGIN_MOD_PRM
___DEF_MOD_PRM(1,___G_add_23_,1)
___END_MOD_PRM

___BEGIN_MOD_C_INIT
___END_MOD_C_INIT

___BEGIN_MOD_GLO
___DEF_MOD_GLO(1,___G_add_23_,1)
___END_MOD_GLO

___BEGIN_MOD_SYM_KEY
___DEF_MOD_SYM(0,___S_add,"add")
___DEF_MOD_SYM(1,___S_add_23_,"add#")
___END_MOD_SYM_KEY

#endif
