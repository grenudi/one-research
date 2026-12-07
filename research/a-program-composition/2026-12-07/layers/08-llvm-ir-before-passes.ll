define internal noundef i32 @_RINvXs2J_NtNtCseom6HVdvq1d_4core5slice4iterINtB7_4ItermENtNtNtNtBb_4iter6traits8iterator8Iterator4foldmNCINvNtNtBY_8adapters3map8map_foldRmmmNCNvCs3ffa20hPz6a_3sum14sum_of_squares0NCINvXsy_NtBW_5accummNtB31_3Sum3sumINtB1I_3MapBF_B2f_EE0E0EB2j_(ptr noundef nonnull %self.0, ptr noundef %self.1, i32 noundef %init) unnamed_addr #2 personality ptr @rust_eh_personality !guid !16 {
start:
  %_32 = alloca [1 x i8], align 1
  %_31 = alloca [1 x i8], align 1
  %len = alloca [8 x i8], align 8
  %i = alloca [8 x i8], align 8
  %acc = alloca [4 x i8], align 4
  %_4 = alloca [1 x i8], align 1
  %_0 = alloca [4 x i8], align 4
  %f = alloca [0 x i8], align 1
  call void @llvm.lifetime.start.p0(ptr %_4)
  br label %bb2

bb2:                                              ; preds = %start
  %0 = icmp ne ptr %self.1, null
  call void @llvm.assume(i1 %0)
  %1 = icmp ne ptr %self.0, null
  call void @llvm.assume(i1 %1)
  %2 = icmp ne ptr %self.1, null
  call void @llvm.assume(i1 %2)
  %3 = icmp eq ptr %self.0, %self.1
  %4 = zext i1 %3 to i8
  store i8 %4, ptr %_4, align 1
  br label %bb3

bb3:                                              ; preds = %bb2
  %5 = load i8, ptr %_4, align 1, !range !17, !noundef !12
  %6 = trunc nuw i8 %5 to i1
  br i1 %6, label %bb4, label %bb5

bb5:                                              ; preds = %bb3
  call void @llvm.lifetime.end.p0(ptr %_4)
  call void @llvm.lifetime.start.p0(ptr %acc)
  store i8 0, ptr %_32, align 1
  store i8 1, ptr %_31, align 1
  store i32 %init, ptr %acc, align 4
  store i64 0, ptr %i, align 8
  br label %bb7

bb4:                                              ; preds = %bb3
  store i8 0, ptr %_32, align 1
  store i32 %init, ptr %_0, align 4
  call void @llvm.lifetime.end.p0(ptr %_4)
  br label %bb12

bb7:                                              ; preds = %bb5
  %7 = icmp ne ptr %self.1, null
  call void @llvm.assume(i1 %7)
  %8 = icmp ne ptr %self.1, null
  call void @llvm.assume(i1 %8)
  %9 = icmp ne ptr %self.0, null
  call void @llvm.assume(i1 %9)
  %10 = icmp ne ptr %self.1, null
  call void @llvm.assume(i1 %10)
  br label %bb22

bb22:                                             ; preds = %bb7
  br label %bb23

bb23:                                             ; preds = %bb22
  br label %bb24

bb24:                                             ; preds = %bb23
  %11 = ptrtoint ptr %self.1 to i64
  %12 = ptrtoint ptr %self.0 to i64
  %13 = sub nuw i64 %11, %12
  %14 = udiv exact i64 %13, 4
  store i64 %14, ptr %len, align 8
  br label %bb8

bb25:                                             ; No predecessors!
; call core::panicking::panic
  call void @_RNvNtCseom6HVdvq1d_4core9panicking5panic(ptr noalias nofree noundef nonnull readonly captures(address, read_provenance) @alloc_ec595fc0e82ef92fc59bd74f68296eae, i64 noundef 73, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_6df5667c587c71b3df42cd2f641e0bf7) #18
  unreachable

bb8:                                              ; preds = %bb11, %bb24
  store i8 0, ptr %_31, align 1
  %_21 = load i32, ptr %acc, align 4, !noundef !12
  %count = load i64, ptr %i, align 8, !noundef !12
  %15 = icmp ne ptr %self.0, null
  call void @llvm.assume(i1 %15)
  %_45 = getelementptr inbounds nuw i32, ptr %self.0, i64 %count
  %16 = icmp ne ptr %_45, null
  call void @llvm.assume(i1 %16)
  %17 = icmp ne ptr %_45, null
  call void @llvm.assume(i1 %17)
; call core::iter::adapters::map::map_fold::<&u32, u32, u32, sum::sum_of_squares::{closure#0}, <u32 as core::iter::traits::accum::Sum>::sum<core::iter::adapters::map::Map<core::slice::iter::Iter<u32>, sum::sum_of_squares::{closure#0}>>::{closure#0}>::{closure#0}
  %_18 = call noundef i32 @_RNCINvNtNtNtCseom6HVdvq1d_4core4iter8adapters3map8map_foldRmmmNCNvCs3ffa20hPz6a_3sum14sum_of_squares0NCINvXsy_NtNtB8_6traits5accummNtB1K_3Sum3sumINtB4_3MapINtNtNtBa_5slice4iter4ItermEBY_EE0E0B12_(ptr noalias nofree noundef nonnull %f, i32 noundef %_21, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(4) %_45)
  br label %bb9

bb9:                                              ; preds = %bb8
  store i32 %_18, ptr %acc, align 4
  br label %bb27

bb27:                                             ; preds = %bb9
  %18 = load i64, ptr %i, align 8, !noundef !12
  %_27 = add nuw i64 %18, 1
  store i64 %_27, ptr %i, align 8
  %_29 = load i64, ptr %i, align 8, !noundef !12
  %_30 = load i64, ptr %len, align 8, !noundef !12
  %_28 = icmp eq i64 %_29, %_30
  br i1 %_28, label %bb10, label %bb11

bb11:                                             ; preds = %bb27
  br label %bb8

bb10:                                             ; preds = %bb27
  %19 = load i32, ptr %acc, align 4, !noundef !12
  store i32 %19, ptr %_0, align 4
  call void @llvm.lifetime.end.p0(ptr %acc)
  br label %bb12

bb12:                                             ; preds = %bb4, %bb10
  %20 = load i32, ptr %_0, align 4, !noundef !12
  ret i32 %20

bb1:                                              ; No predecessors!
  unreachable

bb6:                                              ; No predecessors!
  unreachable

bb13:                                             ; No predecessors!
  unreachable

bb14:                                             ; No predecessors!
  unreachable

bb15:                                             ; No predecessors!
  unreachable

bb16:                                             ; No predecessors!
  unreachable

bb17:                                             ; No predecessors!
  unreachable

bb18:                                             ; No predecessors!
  unreachable

bb20:                                             ; No predecessors!
  unreachable

bb21:                                             ; No predecessors!
  unreachable

bb26:                                             ; No predecessors!
  unreachable
}
define internal noundef i32 @_RNCINvNtNtNtCseom6HVdvq1d_4core4iter8adapters3map8map_foldRmmmNCNvCs3ffa20hPz6a_3sum14sum_of_squares0NCINvXsy_NtNtB8_6traits5accummNtB1K_3Sum3sumINtB4_3MapINtNtNtBa_5slice4iter4ItermEBY_EE0E0B12_(ptr noalias nofree noundef nonnull %_1, i32 noundef %acc, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(4) %elt) unnamed_addr #2 personality ptr @rust_eh_personality !guid !19 {
start:
  %_10 = alloca [1 x i8], align 1
  store i8 1, ptr %_10, align 1
; call sum::sum_of_squares::{closure#0}
  %_7 = call noundef i32 @_RNCNvCs3ffa20hPz6a_3sum14sum_of_squares0B3_(ptr noalias nofree noundef nonnull %_1, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(4) %elt)
  br label %bb1

bb1:                                              ; preds = %start
  store i8 0, ptr %_10, align 1
; call <u32 as core::iter::traits::accum::Sum>::sum::<core::iter::adapters::map::Map<core::slice::iter::Iter<u32>, sum::sum_of_squares::{closure#0}>>::{closure#0}
  %_0 = call noundef i32 @_RNCINvXsy_NtNtNtCseom6HVdvq1d_4core4iter6traits5accummNtB8_3Sum3sumINtNtNtBc_8adapters3map3MapINtNtNtBe_5slice4iter4ItermENCNvCs3ffa20hPz6a_3sum14sum_of_squares0EE0B20_(ptr noalias nofree noundef nonnull %_1, i32 noundef %acc, i32 noundef %_7)
  br label %bb2

bb2:                                              ; preds = %bb1
  ret i32 %_0

bb3:                                              ; No predecessors!
  unreachable

bb4:                                              ; No predecessors!
  unreachable

bb5:                                              ; No predecessors!
  unreachable
}
define internal noundef i32 @_RNCINvXsy_NtNtNtCseom6HVdvq1d_4core4iter6traits5accummNtB8_3Sum3sumINtNtNtBc_8adapters3map3MapINtNtNtBe_5slice4iter4ItermENCNvCs3ffa20hPz6a_3sum14sum_of_squares0EE0B20_(ptr noalias nofree noundef nonnull %_1, i32 noundef %a, i32 noundef %b) unnamed_addr #2 !guid !20 {
start:
  %_4.0 = add i32 %a, %b
  %_4.1 = icmp ult i32 %_4.0, %a
  ret i32 %_4.0
}
define internal noundef i32 @_RNCNvCs3ffa20hPz6a_3sum14sum_of_squares0B3_(ptr noalias nofree noundef nonnull %_1, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(4) %x) unnamed_addr #2 !guid !21 {
start:
  %_3 = load i32, ptr %x, align 4, !noundef !12
  %0 = call { i32, i1 } @llvm.umul.with.overflow.i32(i32 %_3, i32 %_3)
  %_4.0 = extractvalue { i32, i1 } %0, 0
  %_4.1 = extractvalue { i32, i1 } %0, 1
  ret i32 %_4.0
}
define internal noundef i32 @_RNvCs3ffa20hPz6a_3sum14sum_of_squares(ptr noalias nofree noundef nonnull readonly align 4 captures(address, read_provenance) %xs.0, i64 noundef range(i64 0, 2305843009213693952) %xs.1) unnamed_addr #1 !guid !23 {
start:
  %0 = icmp ne ptr %xs.0, null
  call void @llvm.assume(i1 %0)
  %1 = icmp ne ptr %xs.0, null
  call void @llvm.assume(i1 %1)
  %2 = icmp ne ptr %xs.0, null
  call void @llvm.assume(i1 %2)
  %3 = icmp ne ptr %xs.0, null
  call void @llvm.assume(i1 %3)
  %_7 = getelementptr inbounds nuw i32, ptr %xs.0, i64 %xs.1
; call <core::slice::iter::Iter<u32> as core::iter::traits::iterator::Iterator>::fold::<u32, core::iter::adapters::map::map_fold<&u32, u32, u32, sum::sum_of_squares::{closure#0}, <u32 as core::iter::traits::accum::Sum>::sum<core::iter::adapters::map::Map<core::slice::iter::Iter<u32>, sum::sum_of_squares::{closure#0}>>::{closure#0}>::{closure#0}>
  %_0 = call noundef i32 @_RINvXs2J_NtNtCseom6HVdvq1d_4core5slice4iterINtB7_4ItermENtNtNtNtBb_4iter6traits8iterator8Iterator4foldmNCINvNtNtBY_8adapters3map8map_foldRmmmNCNvCs3ffa20hPz6a_3sum14sum_of_squares0NCINvXsy_NtBW_5accummNtB31_3Sum3sumINtB1I_3MapBF_B2f_EE0E0EB2j_(ptr noundef nonnull %xs.0, ptr noundef %_7, i32 noundef 0)
  ret i32 %_0
}
