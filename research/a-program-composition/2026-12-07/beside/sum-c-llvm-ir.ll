define dso_local i32 @sum_of_squares(ptr nofree noundef readonly captures(none) %0, i64 noundef %1) local_unnamed_addr #0 {
  %3 = icmp eq i64 %1, 0
  br i1 %3, label %29, label %4

4:                                                ; preds = %2
  %5 = icmp ult i64 %1, 8
  br i1 %5, label %26, label %6

6:                                                ; preds = %4
  %7 = and i64 %1, -8
  br label %8

8:                                                ; preds = %8, %6
  %9 = phi i64 [ 0, %6 ], [ %20, %8 ]
  %10 = phi <4 x i32> [ zeroinitializer, %6 ], [ %18, %8 ]
  %11 = phi <4 x i32> [ zeroinitializer, %6 ], [ %19, %8 ]
  %12 = getelementptr inbounds nuw [4 x i8], ptr %0, i64 %9
  %13 = getelementptr inbounds nuw i8, ptr %12, i64 16
  %14 = load <4 x i32>, ptr %12, align 4, !tbaa !9
  %15 = load <4 x i32>, ptr %13, align 4, !tbaa !9
  %16 = mul <4 x i32> %14, %14
  %17 = mul <4 x i32> %15, %15
  %18 = add <4 x i32> %16, %10
  %19 = add <4 x i32> %17, %11
  %20 = add nuw i64 %9, 8
  %21 = icmp eq i64 %20, %7
  br i1 %21, label %22, label %8, !llvm.loop !10

22:                                               ; preds = %8
  %23 = add <4 x i32> %19, %18
  %24 = tail call i32 @llvm.vector.reduce.add.v4i32(<4 x i32> %23)
  %25 = icmp eq i64 %1, %7
  br i1 %25, label %29, label %26

26:                                               ; preds = %4, %22
  %27 = phi i64 [ 0, %4 ], [ %7, %22 ]
  %28 = phi i32 [ 0, %4 ], [ %24, %22 ]
  br label %31

29:                                               ; preds = %31, %22, %2
  %30 = phi i32 [ 0, %2 ], [ %24, %22 ], [ %37, %31 ]
  ret i32 %30

31:                                               ; preds = %26, %31
  %32 = phi i64 [ %38, %31 ], [ %27, %26 ]
  %33 = phi i32 [ %37, %31 ], [ %28, %26 ]
  %34 = getelementptr inbounds nuw [4 x i8], ptr %0, i64 %32
  %35 = load i32, ptr %34, align 4, !tbaa !9
  %36 = mul i32 %35, %35
  %37 = add i32 %36, %33
  %38 = add nuw i64 %32, 1
  %39 = icmp eq i64 %38, %1
  br i1 %39, label %29, label %31, !llvm.loop !14
}
