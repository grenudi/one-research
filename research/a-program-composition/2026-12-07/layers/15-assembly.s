_RNvCs3ffa20hPz6a_3sum14sum_of_squares:
	.cfi_startproc
	testq	%rsi, %rsi
	je	.LBB4_1
	cmpq	$8, %rsi
	jae	.LBB4_5
	xorl	%ecx, %ecx
	xorl	%eax, %eax
	jmp	.LBB4_4
.LBB4_1:
	xorl	%eax, %eax
	retq
.LBB4_5:
	movabsq	$2305843009213693944, %rcx
	andq	%rsi, %rcx
	leaq	(,%rsi,4), %rax
	andq	$-32, %rax
	pxor	%xmm0, %xmm0
	xorl	%edx, %edx
	pxor	%xmm1, %xmm1
	.p2align	4
.LBB4_6:
	movdqu	(%rdi,%rdx), %xmm2
	movdqu	16(%rdi,%rdx), %xmm3
	pshufd	$245, %xmm2, %xmm4
	pmuludq	%xmm2, %xmm2
	pshufd	$232, %xmm2, %xmm2
	pmuludq	%xmm4, %xmm4
	pshufd	$232, %xmm4, %xmm4
	punpckldq	%xmm4, %xmm2
	paddd	%xmm2, %xmm1
	pshufd	$245, %xmm3, %xmm2
	pmuludq	%xmm3, %xmm3
	pshufd	$232, %xmm3, %xmm3
	pmuludq	%xmm2, %xmm2
	pshufd	$232, %xmm2, %xmm2
	punpckldq	%xmm2, %xmm3
	paddd	%xmm3, %xmm0
	addq	$32, %rdx
	cmpq	%rdx, %rax
	jne	.LBB4_6
	paddd	%xmm1, %xmm0
	pshufd	$238, %xmm0, %xmm1
	paddd	%xmm0, %xmm1
	pshufd	$85, %xmm1, %xmm0
	paddd	%xmm1, %xmm0
	movd	%xmm0, %eax
	jmp	.LBB4_8
.LBB4_4:
	movl	(%rdi,%rcx,4), %edx
	imull	%edx, %edx
	addl	%edx, %eax
	incq	%rcx
.LBB4_8:
	cmpq	%rcx, %rsi
	jne	.LBB4_4
	retq
.Lfunc_end4:
