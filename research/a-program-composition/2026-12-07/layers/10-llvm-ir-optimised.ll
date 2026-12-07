define internal fastcc noundef i32 @_RNvCs3ffa20hPz6a_3sum14sum_of_squares(ptr noalias nofree noundef nonnull readonly align 4 captures(none) %xs.0, i64 noundef range(i64 0, 2305843009213693952) %xs.1) unnamed_addr #3 personality ptr @rust_eh_personality !guid !16 {
start:
  %0 = icmp eq i64 %xs.1, 0
  br i1 %0, label %_RINvXs2J_NtNtCseom6HVdvq1d_4core5slice4iterINtB7_4ItermENtNtNtNtBb_4iter6traits8iterator8Iterator4foldmNCINvNtNtBY_8adapters3map8map_foldRmmmNCNvCs3ffa20hPz6a_3sum14sum_of_squares0NCINvXsy_NtBW_5accummNtB31_3Sum3sumINtB1I_3MapBF_B2f_EE0E0EB2j_.exit, label %bb8.i.preheader

bb8.i.preheader:                                  ; preds = %start
  %min.iters.check = icmp samesign ult i64 %xs.1, 8
  br i1 %min.iters.check, label %bb8.i.preheader3, label %vector.ph

vector.ph:                                        ; preds = %bb8.i.preheader
  %n.vec = and i64 %xs.1, 2305843009213693944
  br label %vector.body

vector.body:                                      ; preds = %vector.body, %vector.ph
  %index = phi i64 [ 0, %vector.ph ], [ %index.next, %vector.body ]
  %vec.phi = phi <4 x i32> [ zeroinitializer, %vector.ph ], [ %5, %vector.body ]
  %vec.phi1 = phi <4 x i32> [ zeroinitializer, %vector.ph ], [ %6, %vector.body ]
  %1 = getelementptr inbounds nuw [4 x i8], ptr %xs.0, i64 %index
  %2 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %wide.load = load <4 x i32>, ptr %1, align 4
  %wide.load2 = load <4 x i32>, ptr %2, align 4
  %3 = mul <4 x i32> %wide.load, %wide.load
  %4 = mul <4 x i32> %wide.load2, %wide.load2
  %5 = add <4 x i32> %3, %vec.phi
  %6 = add <4 x i32> %4, %vec.phi1
  %index.next = add nuw i64 %index, 8
  %7 = icmp eq i64 %index.next, %n.vec
  br i1 %7, label %middle.block, label %vector.body, !llvm.loop !17

middle.block:                                     ; preds = %vector.body
  %bin.rdx = add <4 x i32> %6, %5
  %8 = tail call i32 @llvm.vector.reduce.add.v4i32(<4 x i32> %bin.rdx)
  %cmp.n = icmp eq i64 %xs.1, %n.vec
  br i1 %cmp.n, label %_RINvXs2J_NtNtCseom6HVdvq1d_4core5slice4iterINtB7_4ItermENtNtNtNtBb_4iter6traits8iterator8Iterator4foldmNCINvNtNtBY_8adapters3map8map_foldRmmmNCNvCs3ffa20hPz6a_3sum14sum_of_squares0NCINvXsy_NtBW_5accummNtB31_3Sum3sumINtB1I_3MapBF_B2f_EE0E0EB2j_.exit, label %bb8.i.preheader3

bb8.i.preheader3:                                 ; preds = %bb8.i.preheader, %middle.block
  %i.sroa.0.0.i.ph = phi i64 [ 0, %bb8.i.preheader ], [ %n.vec, %middle.block ]
  %acc.sroa.0.0.i.ph = phi i32 [ 0, %bb8.i.preheader ], [ %8, %middle.block ]
  br label %bb8.i

bb8.i:                                            ; preds = %bb8.i.preheader3, %bb8.i
  %i.sroa.0.0.i = phi i64 [ %_27.i, %bb8.i ], [ %i.sroa.0.0.i.ph, %bb8.i.preheader3 ]
  %acc.sroa.0.0.i = phi i32 [ %_4.0.i1.i.i, %bb8.i ], [ %acc.sroa.0.0.i.ph, %bb8.i.preheader3 ]
  %_45.i = getelementptr inbounds nuw [4 x i8], ptr %xs.0, i64 %i.sroa.0.0.i
  %_45.val.i = load i32, ptr %_45.i, align 4, !noundef !11
  %_4.0.i.i.i = mul i32 %_45.val.i, %_45.val.i
  %_4.0.i1.i.i = add i32 %_4.0.i.i.i, %acc.sroa.0.0.i
  %_27.i = add nuw nsw i64 %i.sroa.0.0.i, 1
  %_28.i = icmp eq i64 %_27.i, %xs.1
  br i1 %_28.i, label %_RINvXs2J_NtNtCseom6HVdvq1d_4core5slice4iterINtB7_4ItermENtNtNtNtBb_4iter6traits8iterator8Iterator4foldmNCINvNtNtBY_8adapters3map8map_foldRmmmNCNvCs3ffa20hPz6a_3sum14sum_of_squares0NCINvXsy_NtBW_5accummNtB31_3Sum3sumINtB1I_3MapBF_B2f_EE0E0EB2j_.exit, label %bb8.i, !llvm.loop !20

_RINvXs2J_NtNtCseom6HVdvq1d_4core5slice4iterINtB7_4ItermENtNtNtNtBb_4iter6traits8iterator8Iterator4foldmNCINvNtNtBY_8adapters3map8map_foldRmmmNCNvCs3ffa20hPz6a_3sum14sum_of_squares0NCINvXsy_NtBW_5accummNtB31_3Sum3sumINtB1I_3MapBF_B2f_EE0E0EB2j_.exit: ; preds = %bb8.i, %middle.block, %start
  %_0.sroa.0.0.i = phi i32 [ 0, %start ], [ %8, %middle.block ], [ %_4.0.i1.i.i, %bb8.i ]
  ret i32 %_0.sroa.0.0.i
}
