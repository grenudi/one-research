/* Compiler: ECL 26.5.5                                                       */
/* Date: 2026/12/7 20:48 (yyyy/mm/dd)                                         */
/* Machine: Linux 7.3.8-1-cachyos x86_64                                      */
/* Source: /home/mll/.local/share/agent-worktrees/one-research/research-event-lisps-and-layers/research/event-lisps-and-layers/2026-12-07/ecl/add.lisp */
#include <ecl/ecl-cmp.h>
#include "1-add.h"
/* function definition for ADD                                                */
/* optimize speed 3, debug 0, space 0, safety 2                               */
static cl_object L1add(cl_object v1a, cl_object v2b)
{
 cl_object env0 = ECL_NIL;
 const cl_env_ptr cl_env_copy = ecl_process_env();
 cl_object value0;
 ecl_cs_check(cl_env_copy,value0);
L1:;
 value0 = ecl_plus(v1a,v2b);
 cl_env_copy->nvalues = 1;
 return value0;
}
static cl_object L1add_va(cl_narg narg, cl_object v3a, cl_object v4b, ...)
{
 if (ecl_unlikely(narg!=2)) FEwrong_num_arguments(VV[0]);
 {
  return L1add(v3a, v4b);
 }
}
#include "1-add.data"
#ifdef __cplusplus
extern "C"
#endif

ECL_DLLEXPORT void init_fas_CODE(cl_object flag)
{
 const cl_env_ptr cl_env_copy = ecl_process_env();
 cl_object value0;
 cl_object *VVtemp;
 if (flag != OBJNULL){
 Cblock = flag;
 #ifndef ECL_DYNAMIC_VV
 flag->cblock.data = VV;
 #endif
 flag->cblock.data_size = VM;
 flag->cblock.temp_data_size = VMtemp;
 flag->cblock.data_text = compiler_data_text;
 flag->cblock.cfuns_size = compiler_cfuns_size;
 flag->cblock.cfuns = compiler_cfuns;
 flag->cblock.source = ecl_make_constant_base_string("/home/mll/.local/share/agent-worktrees/one-research/research-event-lisps-and-layers/research/event-lisps-and-layers/2026-12-07/ecl/add.lisp",-1);
 return;}
 #ifdef ECL_DYNAMIC_VV
 VV = Cblock->cblock.data;
 #endif
 Cblock->cblock.data_text = (const cl_object *)"@EcLtAg:init_fas_CODE@";
 VVtemp = Cblock->cblock.temp_data;
 ECL_DEFINE_SETF_FUNCTIONS
/* MAKE-LOAD-FORMs                                                            */
/* TOP-LEVEL-FORMs                                                            */
  (cl_env_copy->function=ecl_fdefinition(ECL_SYM("ANNOTATE",1864)))->cfun.entry(4, VV[0], ECL_SYM("LOCATION",1870), VVtemp[0], VVtemp[1]) /*  ANNOTATE */;
  (cl_env_copy->function=ecl_fdefinition(ECL_SYM("ANNOTATE",1864)))->cfun.entry(4, VV[0], ECL_SYM("LAMBDA-LIST",1002), ECL_NIL, VVtemp[2]) /*  ANNOTATE */;
  ecl_cmp_defun(VV[2]);                           /*  ADD                     */
}
