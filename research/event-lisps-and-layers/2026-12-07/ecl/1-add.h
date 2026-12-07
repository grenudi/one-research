
#ifdef __cplusplus
extern "C" {
#endif
static cl_object L1add(cl_object , cl_object );
static cl_object L1add_va(cl_narg, cl_object , cl_object , ...);
static cl_object Cblock;
#define VM 3
#define VMtemp 3
# ifdef ECL_DYNAMIC_VV
static cl_object *VV;
# else
static cl_object VV[VM];
# endif
#define ECL_DEFINE_SETF_FUNCTIONS 
#ifdef __cplusplus
}
#endif
/*
 * Exported Lisp functions
 */
#define compiler_cfuns_size 1
static const struct ecl_cfunfixed compiler_cfuns[] = {
 /*t,m,narg,padding,name=function-location,block=name-location,entry,entry_fixed,file,file_position*/
{t_cfun,0,2,0,ecl_make_fixnum(2),ecl_make_fixnum(1),(cl_objectfn)L1add_va,NULL,ECL_NIL,ecl_make_fixnum(0)},
};

