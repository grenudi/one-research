#include <jank/prelude.hpp>
namespace layers::core {
jank::runtime::obj::small_integer_ref const_23{ _jank_null{ } };
jank::runtime::obj::nil_ref const_17{ _jank_null{ } };
jank::runtime::obj::small_integer_ref const_22{ _jank_null{ } };
jank::runtime::obj::symbol_ref const_14{ _jank_null{ } };
jank::runtime::obj::symbol_ref const_12{ _jank_null{ } };
jank::runtime::var_ref layers_core_SLASH_add_24{ _jank_null{ } };
jank::runtime::var_ref clojure_core_SLASH_println_25{ _jank_null{ } };
jank::runtime::var_ref clojure_core_SLASH_swap_BANG__21{ _jank_null{ } };
jank::runtime::var_ref clojure_core_SLASH_deref_19{ _jank_null{ } };
jank::runtime::var_ref clojure_core_SLASH__STAR_loaded_libs_STAR__18{ _jank_null{ } };
jank::runtime::var_ref clojure_core_SLASH__EQ__16{ _jank_null{ } };
jank::runtime::var_ref clojure_core_SLASH_refer_15{ _jank_null{ } };
jank::runtime::var_ref clojure_core_SLASH_conj_20{ _jank_null{ } };
jank::runtime::var_ref clojure_core_SLASH_in_ns_13{ _jank_null{ } };

extern "C" jank::runtime::object_ref layers_core$add_10_2(jank::runtime::object_ref const add, jank::runtime::object_ref a, jank::runtime::object_ref b) {

#line 2 "/tmp/claude-1000/s/984050979680/scratchpad/jank/src/layers/core.jank"
auto &&v1(jank::runtime::add(a, b));

#line 2 "/tmp/claude-1000/s/984050979680/scratchpad/jank/src/layers/core.jank"
return v1;
}

extern "C" jank::runtime::object_ref layers_core$_main_11_1(jank::runtime::object_ref const _main, jank::runtime::object_ref args) {
auto const v1(const_22);
auto const v2(const_23);
auto const v3(layers_core_SLASH_add_24->deref());

#line 3 "/tmp/claude-1000/s/984050979680/scratchpad/jank/src/layers/core.jank"
auto const v4(v3.call( v1, v2));
auto const v5(clojure_core_SLASH_println_25->deref());

#line 3 "/tmp/claude-1000/s/984050979680/scratchpad/jank/src/layers/core.jank"
auto const v6(v5.call( v4));

#line 3 "/tmp/claude-1000/s/984050979680/scratchpad/jank/src/layers/core.jank"
return v6;
}

extern "C" jank::runtime::object_ref jank_load_layers_core_0(jank::runtime::object_ref const jank_load_layers_core) {
auto const v1(const_12);
auto const v2(clojure_core_SLASH_in_ns_13->deref());

#line 5635 "/__w/jank/jank/compiler+runtime/src/jank/clojure/core.jank"
auto const v3(v2.call( v1));
auto const v4(const_14);
auto const v5(clojure_core_SLASH_refer_15->deref());

#line 5641 "/__w/jank/jank/compiler+runtime/src/jank/clojure/core.jank"
auto const v6(v5.call( v4));
auto const v7(const_12);
auto const v8(const_14);
auto const v9(clojure_core_SLASH__EQ__16->deref());

#line 5643 "/__w/jank/jank/compiler+runtime/src/jank/clojure/core.jank"
auto const v10(v9.call( v7, v8));

#line 5643 "/__w/jank/jank/compiler+runtime/src/jank/clojure/core.jank"
jank::runtime::obj::nil_ref v14{ };

#line 5643 "/__w/jank/jank/compiler+runtime/src/jank/clojure/core.jank"
auto const v15(jank::runtime::truthy(v10));

#line 5643 "/__w/jank/jank/compiler+runtime/src/jank/clojure/core.jank"
if(v15){
auto const v17(const_17);

#line 5643 "/__w/jank/jank/compiler+runtime/src/jank/clojure/core.jank"
v14 = std::move(v17);

#line 5643 "/__w/jank/jank/compiler+runtime/src/jank/clojure/core.jank"
} else {
auto const v20(clojure_core_SLASH__STAR_loaded_libs_STAR__18);
auto const v21(clojure_core_SLASH_deref_19->deref());

#line 5645 "/__w/jank/jank/compiler+runtime/src/jank/clojure/core.jank"
auto const v22(v21.call( v20));
auto const v23(clojure_core_SLASH_conj_20->deref());
auto const v24(const_12);
auto const v25(clojure_core_SLASH_swap_BANG__21->deref());

#line 5645 "/__w/jank/jank/compiler+runtime/src/jank/clojure/core.jank"
auto const v26(v25.call( v22, v23, v24));
auto const v27(const_17);

#line 5643 "/__w/jank/jank/compiler+runtime/src/jank/clojure/core.jank"
v14 = std::move(v27);

#line 5643 "/__w/jank/jank/compiler+runtime/src/jank/clojure/core.jank"
}
auto const v30(_jank_fn(2));
v30->arity_2 = &layers_core$add_10_2;

#line 778 "/__w/jank/jank/compiler+runtime/src/jank/clojure/core.jank"
auto const v31(_jank_var_owned("layers.core/add"));
v31->bind_root(v30)->with_lazy_meta("{:jank/source {:file \"/tmp/claude-1000/s/984050979680/scratchpad/jank/src/layers/core.jank\", :start {:offset 23, :line 2, :col 7}, :end {:offset 26, :line 2, :col 10}}, :arglists (quote ([a b]))}")->set_dynamic(false);
auto const v32(_jank_vfn(128));
v32->arity_1 = &layers_core$_main_11_1;

#line 778 "/__w/jank/jank/compiler+runtime/src/jank/clojure/core.jank"
auto const v33(_jank_var_owned("layers.core/-main"));
v33->bind_root(v32)->with_lazy_meta("{:jank/source {:file \"/tmp/claude-1000/s/984050979680/scratchpad/jank/src/layers/core.jank\", :start {:offset 48, :line 3, :col 7}, :end {:offset 53, :line 3, :col 12}}, :arglists (quote ([& args]))}")->set_dynamic(false);

#line 778 "/__w/jank/jank/compiler+runtime/src/jank/clojure/core.jank"
return v33;
}
extern "C" void jank_load_layers_core(){jank_ns_intern_c("layers.core");jank_ns_set_symbol_counter("layers.core", 25);
GC_add_roots(&layers::core::layers_core_SLASH_add_24, (&layers::core::clojure_core_SLASH_in_ns_13 + 1));
new (&layers::core::layers_core_SLASH_add_24) auto(_jank_var("layers.core/add"));
new (&layers::core::clojure_core_SLASH_println_25) auto(_jank_var("clojure.core/println"));
new (&layers::core::clojure_core_SLASH_swap_BANG__21) auto(_jank_var("clojure.core/swap!"));
new (&layers::core::clojure_core_SLASH_deref_19) auto(_jank_var("clojure.core/deref"));
new (&layers::core::clojure_core_SLASH__STAR_loaded_libs_STAR__18) auto(_jank_var("clojure.core/*loaded-libs*"));
new (&layers::core::clojure_core_SLASH__EQ__16) auto(_jank_var("clojure.core/="));
new (&layers::core::clojure_core_SLASH_refer_15) auto(_jank_var("clojure.core/refer"));
new (&layers::core::clojure_core_SLASH_conj_20) auto(_jank_var("clojure.core/conj"));
new (&layers::core::clojure_core_SLASH_in_ns_13) auto(_jank_var("clojure.core/in-ns"));
GC_add_roots(&layers::core::const_23, (&layers::core::const_12 + 1));
new (&layers::core::const_23) auto(_jank_small_int(2));
new (&layers::core::const_17) auto(jank::runtime::jank_nil);
new (&layers::core::const_22) auto(_jank_small_int(1));
new (&layers::core::const_14) auto(_jank_symbol( "", "clojure.core"));
new (&layers::core::const_12) auto(_jank_symbol( "", "layers.core"));
auto const fnexpr_26(_jank_fn(0));fnexpr_26->arity_0 = &jank_load_layers_core_0;fnexpr_26->call();
}
}
