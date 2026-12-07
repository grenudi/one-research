Disassembly: ; ModuleID = 'compile-15401'
source_filename = "compile-15401"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@__clasp_literals_15400-dummy = internal global [0 x ptr]
@":::global-str-ADD^COMMON-LISP-USER^FN^^" = private unnamed_addr constant [26 x i8] c"ADD^COMMON-LISP-USER^FN^^\00"
@":::global-str-LAMBDA^COMMON-LISP^FN^^" = private unnamed_addr constant [24 x i8] c"LAMBDA^COMMON-LISP^FN^^\00"

define internal { ptr, i64 } @"ADD^COMMON-LISP-USER^FN^^-lcl"(ptr %0, ptr %1) #0 personality ptr @__gxx_personality_v0 !dbg !3 {
entry:
  %exn.slot = alloca ptr, align 8, !dbg !7
  %ehselector.slot = alloca i32, align 8, !dbg !7
  %go-index.slot = alloca i64, align 8, !dbg !7
  br label %body, !dbg !7

body:                                             ; preds = %entry
  br label %add-start

add-start:                                        ; preds = %body
  %const = load ptr, ptr getelementptr ([0 x ptr], ptr @__clasp_literals_15400-dummy, i64 0, i64 2), align 8, !dbg !8
  %gep = getelementptr inbounds i8, ptr %const, i64 15, !dbg !8
  %2 = load atomic ptr, ptr %gep monotonic, align 8, !dbg !8
  %gep1 = getelementptr inbounds i8, ptr %2, i64 7, !dbg !8
  %"global-entry-point*" = load ptr, ptr %gep1, align 8, !dbg !8
  %gep2 = getelementptr inbounds i8, ptr %"global-entry-point*", i64 31, !dbg !8
  %"xep-2-i8**" = getelementptr inbounds ptr, ptr %gep2, i32 3, !dbg !8
  %"xep-2-i8*" = load ptr, ptr %"xep-2-i8**", align 8, !dbg !8
  %3 = call { ptr, i64 } %"xep-2-i8*"(ptr %2, ptr %0, ptr %1), !dbg !8
  ret { ptr, i64 } %3, !dbg !9
}

define internal { ptr, i64 } @"ADD^COMMON-LISP-USER^FN^^-xep"(ptr %0, i64 %1, ptr %2) #0 personality ptr @__gxx_personality_v0 !dbg !10 {
entry:
  %vaslist = alloca { ptr, i64 }, i32 2, align 8, !dbg !11
  %"args*" = getelementptr inbounds nuw { ptr, i64 }, ptr %vaslist, i32 0, i32 0, !dbg !11
  store ptr %2, ptr %"args*", align 8, !dbg !11
  %"nargs*" = getelementptr inbounds nuw { ptr, i64 }, ptr %vaslist, i32 0, i32 1, !dbg !11
  %3 = shl i64 %1, 2, !dbg !11
  store i64 %3, ptr %"nargs*", align 8, !dbg !11
  %4 = icmp ult i64 %1, 2, !dbg !11
  br i1 %4, label %wrong-num-args, label %enough-arguments, !dbg !11

wrong-num-args:                                   ; preds = %enough-arguments, %entry
  call void @cc_wrong_number_of_arguments(ptr %0, i64 %1, i64 2, i64 2)
  unreachable

from-invoke-that-never-returns:                   ; No predecessors!
  unreachable

enough-arguments:                                 ; preds = %entry
  %"gvp-args*" = getelementptr inbounds nuw { ptr, i64 }, ptr %vaslist, i32 0, i32 0, !dbg !11
  %gvp-args = load ptr, ptr %"gvp-args*", align 8, !dbg !11
  %gvp-val = load ptr, ptr %gvp-args, align 8, !dbg !11
  %gep = getelementptr inbounds ptr, ptr %gvp-args, i32 1, !dbg !11
  %"gvp-nargs*" = getelementptr inbounds nuw { ptr, i64 }, ptr %vaslist, i32 0, i32 1, !dbg !11
  %5 = load i64, ptr %"gvp-nargs*", align 8, !dbg !11
  %6 = sub i64 %5, 4, !dbg !11
  store ptr %gep, ptr %"gvp-args*", align 8, !dbg !11
  store i64 %6, ptr %"gvp-nargs*", align 8, !dbg !11
  %"gvp-args*1" = getelementptr inbounds nuw { ptr, i64 }, ptr %vaslist, i32 0, i32 0, !dbg !11
  %gvp-args2 = load ptr, ptr %"gvp-args*1", align 8, !dbg !11
  %gvp-val3 = load ptr, ptr %gvp-args2, align 8, !dbg !11
  %gep4 = getelementptr inbounds ptr, ptr %gvp-args2, i32 1, !dbg !11
  %"gvp-nargs*5" = getelementptr inbounds nuw { ptr, i64 }, ptr %vaslist, i32 0, i32 1, !dbg !11
  %7 = load i64, ptr %"gvp-nargs*5", align 8, !dbg !11
  %8 = sub i64 %7, 4, !dbg !11
  store ptr %gep4, ptr %"gvp-args*1", align 8, !dbg !11
  store i64 %8, ptr %"gvp-nargs*5", align 8, !dbg !11
  %const = load ptr, ptr @__clasp_literals_15400-dummy, align 8, !dbg !11
  %const6 = load ptr, ptr getelementptr ([0 x ptr], ptr @__clasp_literals_15400-dummy, i64 0, i64 1), align 8, !dbg !11
  %9 = icmp ugt i64 %1, 2, !dbg !11
  br i1 %9, label %wrong-num-args, label %enough-arguments7, !dbg !11

enough-arguments7:                                ; preds = %enough-arguments
  call void @cc_signal_interrupts(), !dbg !11
  %10 = call { ptr, i64 } @"ADD^COMMON-LISP-USER^FN^^-lcl"(ptr %gvp-val, ptr %gvp-val3), !dbg !11
  ret { ptr, i64 } %10, !dbg !11
}

define internal { ptr, i64 } @"ADD^COMMON-LISP-USER^FN^^-xep2"(ptr %0, ptr %1, ptr %2) #0 personality ptr @__gxx_personality_v0 !dbg !12 {
entry:
  br i1 false, label %wrong-num-args, label %enough-arguments, !dbg !13

wrong-num-args:                                   ; preds = %enough-arguments, %entry
  call void @cc_wrong_number_of_arguments(ptr %0, i64 2, i64 2, i64 2)
  unreachable

from-invoke-that-never-returns:                   ; No predecessors!
  unreachable

enough-arguments:                                 ; preds = %entry
  br i1 false, label %wrong-num-args, label %enough-arguments1, !dbg !13

enough-arguments1:                                ; preds = %enough-arguments
  call void @cc_signal_interrupts(), !dbg !13
  %3 = call { ptr, i64 } @"ADD^COMMON-LISP-USER^FN^^-lcl"(ptr %1, ptr %2), !dbg !13
  ret { ptr, i64 } %3, !dbg !13
}

declare void @general_entry_point_redirect_0(ptr) #1

declare void @general_entry_point_redirect_1(ptr, ptr) #1

declare void @general_entry_point_redirect_3(ptr, ptr, ptr, ptr) #1

declare void @general_entry_point_redirect_4(ptr, ptr, ptr, ptr, ptr) #1

declare void @general_entry_point_redirect_5(ptr, ptr, ptr, ptr, ptr, ptr) #1

define internal ptr @"LAMBDA^COMMON-LISP^FN^^-lcl"() #0 personality ptr @__gxx_personality_v0 !dbg !14 {
entry:
  %exn.slot = alloca ptr, align 8, !dbg !15
  %ehselector.slot = alloca i32, align 8, !dbg !15
  %go-index.slot = alloca i64, align 8, !dbg !15
  br label %body, !dbg !15

body:                                             ; preds = %entry
  br label %"(lambda ())-start"

"(lambda ())-start":                              ; preds = %body
  %const = load ptr, ptr getelementptr ([0 x ptr], ptr @__clasp_literals_15400-dummy, i64 0, i64 3), align 8, !dbg !16
  %const1 = load ptr, ptr getelementptr ([0 x ptr], ptr @__clasp_literals_15400-dummy, i64 0, i64 4), align 8, !dbg !16
  %const2 = load ptr, ptr getelementptr ([0 x ptr], ptr @__clasp_literals_15400-dummy, i64 0, i64 5), align 8, !dbg !16
  %gep = getelementptr inbounds i8, ptr %const2, i64 15, !dbg !16
  %0 = load atomic ptr, ptr %gep monotonic, align 8, !dbg !16
  %gep3 = getelementptr inbounds i8, ptr %0, i64 7, !dbg !16
  %"global-entry-point*" = load ptr, ptr %gep3, align 8, !dbg !16
  %gep4 = getelementptr inbounds i8, ptr %"global-entry-point*", i64 31, !dbg !16
  %"xep-2-i8**" = getelementptr inbounds ptr, ptr %gep4, i32 3, !dbg !16
  %"xep-2-i8*" = load ptr, ptr %"xep-2-i8**", align 8, !dbg !16
  %1 = call { ptr, i64 } %"xep-2-i8*"(ptr %0, ptr %const1, ptr %const), !dbg !16
  %const5 = load ptr, ptr getelementptr ([0 x ptr], ptr @__clasp_literals_15400-dummy, i64 0, i64 3), align 8, !dbg !16
  ret ptr %const5, !dbg !17
}

define internal { ptr, i64 } @"LAMBDA^COMMON-LISP^FN^^-xep"(ptr %0, i64 %1, ptr %2) #0 personality ptr @__gxx_personality_v0 !dbg !18 {
entry:
  %vaslist = alloca { ptr, i64 }, i32 2, align 8, !dbg !19
  %"args*" = getelementptr inbounds nuw { ptr, i64 }, ptr %vaslist, i32 0, i32 0, !dbg !19
  store ptr %2, ptr %"args*", align 8, !dbg !19
  %"nargs*" = getelementptr inbounds nuw { ptr, i64 }, ptr %vaslist, i32 0, i32 1, !dbg !19
  %3 = shl i64 %1, 2, !dbg !19
  store i64 %3, ptr %"nargs*", align 8, !dbg !19
  %const = load ptr, ptr @__clasp_literals_15400-dummy, align 8, !dbg !19
  %const1 = load ptr, ptr getelementptr ([0 x ptr], ptr @__clasp_literals_15400-dummy, i64 0, i64 1), align 8, !dbg !19
  %4 = icmp ugt i64 %1, 0, !dbg !19
  br i1 %4, label %wrong-num-args, label %enough-arguments, !dbg !19

wrong-num-args:                                   ; preds = %entry
  call void @cc_wrong_number_of_arguments(ptr %0, i64 %1, i64 0, i64 0)
  unreachable

from-invoke-that-never-returns:                   ; No predecessors!
  unreachable

enough-arguments:                                 ; preds = %entry
  call void @cc_signal_interrupts(), !dbg !19
  %5 = call ptr @"LAMBDA^COMMON-LISP^FN^^-lcl"(), !dbg !19
  %ret0 = insertvalue { ptr, i64 } undef, ptr %5, 0, !dbg !19
  %nret = insertvalue { ptr, i64 } %ret0, i64 1, 1, !dbg !19
  ret { ptr, i64 } %nret, !dbg !19
}

define internal { ptr, i64 } @"LAMBDA^COMMON-LISP^FN^^-xep0"(ptr %0) #0 personality ptr @__gxx_personality_v0 !dbg !20 {
entry:
  br i1 false, label %wrong-num-args, label %enough-arguments, !dbg !21

wrong-num-args:                                   ; preds = %entry
  call void @cc_wrong_number_of_arguments(ptr %0, i64 0, i64 0, i64 0)
  unreachable

from-invoke-that-never-returns:                   ; No predecessors!
  unreachable

enough-arguments:                                 ; preds = %entry
  call void @cc_signal_interrupts(), !dbg !21
  %1 = call ptr @"LAMBDA^COMMON-LISP^FN^^-lcl"(), !dbg !21
  %ret0 = insertvalue { ptr, i64 } undef, ptr %1, 0, !dbg !21
  %nret = insertvalue { ptr, i64 } %ret0, i64 1, 1, !dbg !21
  ret { ptr, i64 } %nret, !dbg !21
}

declare void @general_entry_point_redirect_2(ptr, ptr, ptr) #1

; Function Attrs: nounwind
declare i32 @__gxx_personality_v0(...) #2

; Function Attrs: noreturn
declare void @cc_wrong_number_of_arguments(ptr, i64, i64, i64) #3

declare void @cc_signal_interrupts() #1

attributes #0 = { "frame-pointer"="all" "uwtable"="async" }
attributes #1 = { "frame-pointer"="all" }
attributes #2 = { nounwind "frame-pointer"="all" }
attributes #3 = { noreturn "frame-pointer"="all" }

!llvm.ident = !{!0}
!llvm.dbg.cu = !{!1}

!0 = !{!"Clasp"}
!1 = distinct !DICompileUnit(language: DW_LANG_C_plus_plus, file: !2, producer: "clasp Common Lisp compiler", isOptimized: false, flags: "-v", runtimeVersion: 1, splitDebugFilename: "the-split-name.log", emissionKind: FullDebug)
!2 = !DIFile(filename: "repl-code", directory: ".", source: ";;")
!3 = distinct !DISubprogram(name: "ADD^COMMON-LISP-USER^FN^^-lcl", linkageName: "ADD^COMMON-LISP-USER^FN^^-lcl", scope: !2, file: !2, line: 999909, type: !4, scopeLine: 999909, spFlags: DISPFlagDefinition, unit: !1)
!4 = !DISubroutineType(types: !5)
!5 = !{!6}
!6 = !DIBasicType(name: "int", size: 64, encoding: DW_ATE_signed_fixed)
!7 = !DILocation(line: 999909, scope: !3)
!8 = !DILocation(line: 999902, scope: !3)
!9 = !DILocation(line: 999903, scope: !3)
!10 = distinct !DISubprogram(name: "ADD^COMMON-LISP-USER^FN^^-xep", linkageName: "ADD^COMMON-LISP-USER^FN^^-xep", scope: !2, file: !2, line: 999909, type: !4, scopeLine: 999909, spFlags: DISPFlagDefinition, unit: !1)
!11 = !DILocation(line: 999909, scope: !10)
!12 = distinct !DISubprogram(name: "ADD^COMMON-LISP-USER^FN^^-xep2", linkageName: "ADD^COMMON-LISP-USER^FN^^-xep2", scope: !2, file: !2, line: 999909, type: !4, scopeLine: 999909, spFlags: DISPFlagDefinition, unit: !1)
!13 = !DILocation(line: 999909, scope: !12)
!14 = distinct !DISubprogram(name: "LAMBDA^COMMON-LISP^FN^^-lcl", linkageName: "LAMBDA^COMMON-LISP^FN^^-lcl", scope: !2, file: !2, line: 999909, type: !4, scopeLine: 999909, spFlags: DISPFlagDefinition, unit: !1)
!15 = !DILocation(line: 999909, scope: !14)
!16 = !DILocation(line: 999902, scope: !14)
!17 = !DILocation(line: 999903, scope: !14)
!18 = distinct !DISubprogram(name: "LAMBDA^COMMON-LISP^FN^^-xep", linkageName: "LAMBDA^COMMON-LISP^FN^^-xep", scope: !2, file: !2, line: 999909, type: !4, scopeLine: 999909, spFlags: DISPFlagDefinition, unit: !1)
!19 = !DILocation(line: 999909, scope: !18)
!20 = distinct !DISubprogram(name: "LAMBDA^COMMON-LISP^FN^^-xep0", linkageName: "LAMBDA^COMMON-LISP^FN^^-xep0", scope: !2, file: !2, line: 999909, type: !4, scopeLine: 999909, spFlags: DISPFlagDefinition, unit: !1)
!21 = !DILocation(line: 999909, scope: !20)

