layers_core$add_10_2:                   # @"layers_core$add_10_2"
.Llayers_core$add_10_2$local:
	.type	.Llayers_core$add_10_2$local,@function
.Lfunc_begin0:
	.cfi_startproc
	.cfi_personality 155, DW.ref.__gxx_personality_v0
	.cfi_lsda 27, .Lexception0
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	pushq	%r15
	.cfi_def_cfa_offset 24
	pushq	%r14
	.cfi_def_cfa_offset 32
	pushq	%r12
	.cfi_def_cfa_offset 40
	pushq	%rbx
	.cfi_def_cfa_offset 48
	subq	$176, %rsp
	.cfi_def_cfa_offset 224
	.cfi_offset %rbx, -48
	.cfi_offset %r12, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	.cfi_offset %rbp, -16
	movq	%rdx, %rax
	movabsq	$-4294967296, %r15              # imm = 0xFFFFFFFF00000000
	movq	%rsi, 168(%rsp)
	movq	%rsi, %rcx
	shrq	$32, %rcx
	cmpl	$-458752, %ecx                  # imm = 0xFFF90000
	jne	.LBB0_3
# %bb.1:
	movq	%rax, 96(%rsp)
	andq	%rax, %r15
	movabsq	$-1970324836974592, %rbx        # imm = 0xFFF9000000000000
	cmpq	%rbx, %r15
	jne	.LBB0_6
# %bb.2:
	addl	%esi, %eax
	orq	%rbx, %rax
	jmp	.LBB0_83
.LBB0_3:
	movabsq	$-2251799813685248, %r14        # imm = 0xFFF8000000000000
	movq	%rsi, %rcx
	shrq	$51, %rcx
	cmpl	$8190, %ecx                     # imm = 0x1FFE
	ja	.LBB0_8
# %bb.4:
	movq	%rsi, %xmm1
	movq	%rax, 96(%rsp)
	andq	%rax, %r15
	movabsq	$-1970324836974592, %rcx        # imm = 0xFFF9000000000000
	cmpq	%rcx, %r15
	jne	.LBB0_12
# %bb.5:
	cvtsi2sd	%eax, %xmm0
	jmp	.LBB0_81
.LBB0_6:
	movq	%rax, %rcx
	shrq	$51, %rcx
	cmpl	$8190, %ecx                     # imm = 0x1FFE
	ja	.LBB0_14
# %bb.7:
	movq	%rax, %xmm0
	cvtsi2sd	%esi, %xmm1
	jmp	.LBB0_81
.LBB0_8:
	movabsq	$281474976710655, %rbx          # imm = 0xFFFFFFFFFFFF
	movq	%rsi, %rdi
	andq	%rbx, %rsi
	movzbl	8(%rsi), %ecx
	addl	$-2, %ecx
	cmpl	$6, %ecx
	ja	.LBB0_151
# %bb.9:
	leaq	.LJTI0_0(%rip), %rdx
	movslq	(%rdx,%rcx,4), %rcx
	addq	%rdx, %rcx
	jmpq	*%rcx
.LBB0_10:
	movq	%rax, 96(%rsp)
	andq	%rax, %r15
	movabsq	$-1970324836974592, %rcx        # imm = 0xFFF9000000000000
	cmpq	%rcx, %r15
	jne	.LBB0_47
# %bb.11:
	movslq	%eax, %rdi
	addq	16(%rsi), %rdi
	jmp	.LBB0_17
.LBB0_12:
	cmpq	%r14, %rax
	jae	.LBB0_18
# %bb.13:
	movq	%rax, %xmm0
	jmp	.LBB0_81
.LBB0_14:
	movabsq	$281474976710655, %rdx          # imm = 0xFFFFFFFFFFFF
	andq	%rax, %rdx
	movzbl	8(%rdx), %ecx
	addl	$-2, %ecx
	cmpl	$6, %ecx
	ja	.LBB0_156
# %bb.15:
	leaq	.LJTI0_9(%rip), %rdi
	movslq	(%rdi,%rcx,4), %rcx
	addq	%rdi, %rcx
	jmpq	*%rcx
.LBB0_16:
	movslq	%esi, %rdi
	addq	16(%rdx), %rdi
.LBB0_17:
	callq	_ZN4jank7runtime8make_boxIxQsr3stdE13is_integral_vIT_EEENS0_4orefINS0_6objectEEES2_
	jmp	.LBB0_83
.LBB0_18:
	movabsq	$281474976710655, %rdi          # imm = 0xFFFFFFFFFFFF
	andq	%rax, %rdi
	movzbl	8(%rdi), %ecx
	addl	$-2, %ecx
	cmpl	$6, %ecx
	ja	.LBB0_161
# %bb.19:
	leaq	.LJTI0_8(%rip), %rdx
	movslq	(%rdx,%rcx,4), %rcx
	addq	%rdx, %rcx
	jmpq	*%rcx
.LBB0_20:
	cvtsi2sdq	16(%rdi), %xmm0
	jmp	.LBB0_81
.LBB0_21:
	movq	%rax, 96(%rsp)
	andq	%rax, %r15
	movabsq	$-1970324836974592, %rcx        # imm = 0xFFF9000000000000
	cmpq	%rcx, %r15
	jne	.LBB0_34
# %bb.22:
	cvtsi2sd	%eax, %xmm0
	jmp	.LBB0_36
.LBB0_23:
	movq	%rax, 96(%rsp)
	andq	%rax, %r15
	movabsq	$-1970324836974592, %rcx        # imm = 0xFFF9000000000000
	cmpq	%rcx, %r15
	jne	.LBB0_41
# %bb.24:
	addq	$16, %rsi
	movq	%rsi, 104(%rsp)
	movl	%eax, 112(%rsp)
	leaq	16(%rsp), %rbx
	leaq	104(%rsp), %rsi
	movq	%rbx, %rdi
	xorl	%edx, %edx
	callq	_ZN5boost14multiprecision6numberINS0_8backends15cpp_int_backendILm0ELm0ELNS0_16cpp_integer_typeE1ELNS0_18cpp_int_check_typeE0ESaIyEEELNS0_26expression_template_optionE1EEC2INS0_6detail14add_immediatesES9_ivvEERKNSB_10expressionIT_T0_T1_T2_T3_EEPNSt9enable_ifIXsr3std14is_convertibleINSJ_11result_typeES9_EE5valueEvE4typeE
.Ltmp73:                                # EH_LABEL
	movq	%rbx, %rdi
	callq	_ZN4jank7runtime8make_boxERKN5boost14multiprecision6numberINS2_8backends15cpp_int_backendILm0ELm0ELNS2_16cpp_integer_typeE1ELNS2_18cpp_int_check_typeE0ESaIyEEELNS2_26expression_template_optionE1EEE
.Ltmp74:                                # EH_LABEL
	jmp	.LBB0_38
.LBB0_25:
	movq	%rax, 96(%rsp)
	andq	%rax, %r15
	movabsq	$-1970324836974592, %rcx        # imm = 0xFFF9000000000000
	cmpq	%rcx, %r15
	jne	.LBB0_45
# %bb.26:
	addq	$12, %rsi
	movabsq	$68719476736, %rcx              # imm = 0x1000000000
	movq	%rcx, 88(%rsp)
	xorpd	%xmm0, %xmm0
	movapd	%xmm0, 16(%rsp)
	movapd	%xmm0, 32(%rsp)
	movapd	%xmm0, 48(%rsp)
	movapd	%xmm0, 64(%rsp)
	movq	$0, 77(%rsp)
	cltq
	movq	%rax, 104(%rsp)
	leaq	16(%rsp), %rbx
	leaq	104(%rsp), %rdx
	movq	%rbx, %rdi
	callq	_ZN5boost14multiprecision11default_ops8eval_addINS0_8backends13cpp_dec_floatILj100EivEES5_xEEvRT_RKT0_RKT1_
	jmp	.LBB0_72
.LBB0_27:
	movq	%rax, %r12
	callq	_ZN4jank7runtime13expect_objectINS0_3obj13small_integerEQsr8behaviorE11object_likeIT_EEENS0_4orefIS4_EENS5_INS0_6objectEEE@PLT
                                        # kill: def $eax killed $eax def $rax
	movq	%r12, %rdi
	movq	%r12, 96(%rsp)
	andq	%r12, %r15
	movabsq	$-1970324836974592, %r12        # imm = 0xFFF9000000000000
	cmpq	%r12, %r15
	jne	.LBB0_50
# %bb.28:
	addl	%edi, %eax
	orq	%r12, %rax
	jmp	.LBB0_83
.LBB0_29:
	movq	%rax, %r12
	callq	_ZN4jank7runtime13expect_objectINS0_3obj10small_realEQsr8behaviorE11object_likeIT_EEENS0_4orefIS4_EENS5_INS0_6objectEEE@PLT
	movq	%r12, %rdi
	movq	%r12, 96(%rsp)
	andq	%r12, %r15
	movabsq	$-1970324836974592, %rax        # imm = 0xFFF9000000000000
	cmpq	%rax, %r15
	jne	.LBB0_54
# %bb.30:
	cvtsi2sd	%edi, %xmm1
	jmp	.LBB0_56
.LBB0_31:
	movq	%rax, 96(%rsp)
	andq	%rax, %r15
	movabsq	$-1970324836974592, %rcx        # imm = 0xFFF9000000000000
	cmpq	%rcx, %r15
	jne	.LBB0_59
# %bb.32:
	addq	$16, %rsi
	leaq	16(%rsp), %rbx
	movq	%rbx, %rdi
	movl	%eax, %edx
	callq	_ZN4jank7runtime3objplIiQsr3stdE13is_integral_vIT_EEENS1_10ratio_dataERKS4_S3_@PLT
.Ltmp17:                                # EH_LABEL
	movq	%rbx, %rdi
	callq	_ZN4jank7runtime8make_boxERKNS0_3obj10ratio_dataE
.Ltmp18:                                # EH_LABEL
	jmp	.LBB0_58
.LBB0_33:
	cvtsi2sd	%esi, %xmm0
	addsd	16(%rdx), %xmm0
	movq	%xmm0, %rax
	jmp	.LBB0_83
.LBB0_34:
	cmpq	%r14, %rax
	jae	.LBB0_63
# %bb.35:
	movq	%rax, %xmm0
.LBB0_36:
	addsd	16(%rsi), %xmm0
	movq	%xmm0, %rax
	jmp	.LBB0_83
.LBB0_37:
	addq	$16, %rdx
	movl	%esi, 104(%rsp)
	movq	%rdx, 112(%rsp)
	leaq	16(%rsp), %rbx
	leaq	104(%rsp), %rsi
	movq	%rbx, %rdi
	xorl	%edx, %edx
	callq	_ZN5boost14multiprecision6numberINS0_8backends15cpp_int_backendILm0ELm0ELNS0_16cpp_integer_typeE1ELNS0_18cpp_int_check_typeE0ESaIyEEELNS0_26expression_template_optionE1EEC2INS0_6detail14add_immediatesEiS9_vvEERKNSB_10expressionIT_T0_T1_T2_T3_EEPNSt9enable_ifIXsr3std14is_convertibleINSJ_11result_typeES9_EE5valueEvE4typeE
.Ltmp135:                               # EH_LABEL
	movq	%rbx, %rdi
	callq	_ZN4jank7runtime8make_boxERKN5boost14multiprecision6numberINS2_8backends15cpp_int_backendILm0ELm0ELNS2_16cpp_integer_typeE1ELNS2_18cpp_int_check_typeE0ESaIyEEELNS2_26expression_template_optionE1EEE
.Ltmp136:                               # EH_LABEL
.LBB0_38:
	movabsq	$-1688849860263936, %rcx        # imm = 0xFFFA000000000000
	orq	%rcx, %rax
	cmpb	$0, 41(%rsp)
	jne	.LBB0_83
# %bb.39:
	cmpb	$0, 42(%rsp)
	jne	.LBB0_83
# %bb.40:
	movq	16(%rsp), %rsi
	movq	24(%rsp), %rdi
	shlq	$3, %rsi
	movq	%rax, %rbx
	callq	_ZdlPvm@PLT
	movq	%rbx, %rax
	jmp	.LBB0_83
.LBB0_41:
	cmpq	%r14, %rax
	jae	.LBB0_67
# %bb.42:
	movq	%rax, 8(%rsp)                   # 8-byte Spill
	addq	$16, %rsi
.LBB0_43:
	movq	%rsi, %rdi
	jmp	.LBB0_126
.LBB0_44:
	addq	$12, %rdx
	movabsq	$68719476736, %rax              # imm = 0x1000000000
	movq	%rax, 88(%rsp)
	xorpd	%xmm0, %xmm0
	movapd	%xmm0, 16(%rsp)
	movapd	%xmm0, 32(%rsp)
	movapd	%xmm0, 48(%rsp)
	movapd	%xmm0, 64(%rsp)
	movq	$0, 77(%rsp)
	movslq	%esi, %rax
	movq	%rax, 104(%rsp)
	leaq	16(%rsp), %rbx
	leaq	104(%rsp), %rax
	movq	%rbx, %rdi
	movq	%rdx, %rsi
	movq	%rax, %rdx
	callq	_ZN5boost14multiprecision11default_ops8eval_addINS0_8backends13cpp_dec_floatILj100EivEES5_xEEvRT_RKT0_RKT1_
	jmp	.LBB0_72
.LBB0_45:
	cmpq	%r14, %rax
	jae	.LBB0_75
# %bb.46:
	movq	%rax, 104(%rsp)
	addq	$12, %rsi
	movabsq	$68719476736, %rax              # imm = 0x1000000000
	movq	%rax, 88(%rsp)
	xorpd	%xmm0, %xmm0
	movapd	%xmm0, 16(%rsp)
	movapd	%xmm0, 32(%rsp)
	movapd	%xmm0, 48(%rsp)
	movapd	%xmm0, 64(%rsp)
	movq	$0, 77(%rsp)
	leaq	16(%rsp), %rbx
	leaq	104(%rsp), %rdx
	jmp	.LBB0_71
.LBB0_47:
	cmpq	%r14, %rax
	jae	.LBB0_84
# %bb.48:
	movq	%rax, %xmm0
	cvtsi2sdq	16(%rsi), %xmm1
	jmp	.LBB0_81
.LBB0_49:
	movq	%rax, %rdi
	movq	%rsi, %r14
	callq	_ZN4jank7runtime13expect_objectINS0_3obj13small_integerEQsr8behaviorE11object_likeIT_EEENS0_4orefIS4_EENS5_INS0_6objectEEE@PLT
                                        # kill: def $eax killed $eax def $rax
	addl	%r14d, %eax
	orq	%rbx, %rax
	jmp	.LBB0_83
.LBB0_50:
	cmpq	%r14, %rdi
	jae	.LBB0_87
# %bb.51:
	movq	%rdi, %xmm0
	cvtsi2sd	%eax, %xmm1
	jmp	.LBB0_81
.LBB0_52:
	movq	%rax, %rdi
	movq	%rsi, %rbx
.LBB0_53:
	callq	_ZN4jank7runtime13expect_objectINS0_3obj10small_realEQsr8behaviorE11object_likeIT_EEENS0_4orefIS4_EENS5_INS0_6objectEEE@PLT
	cvtsi2sd	%ebx, %xmm1
	jmp	.LBB0_81
.LBB0_54:
	cmpq	%r14, %rdi
	jae	.LBB0_91
# %bb.55:
	movq	%rdi, %xmm1
.LBB0_56:
	addsd	%xmm1, %xmm0
	movq	%xmm0, %rax
	jmp	.LBB0_83
.LBB0_57:
	addq	$16, %rdx
	leaq	16(%rsp), %rbx
	movq	%rbx, %rdi
                                        # kill: def $esi killed $esi killed $rsi
	callq	_ZN4jank7runtime3objplIiQsr3stdE13is_integral_vIT_EEENS1_10ratio_dataES3_RKS4_@PLT
.Ltmp132:                               # EH_LABEL
	movq	%rbx, %rdi
	callq	_ZN4jank7runtime8make_boxERKNS0_3obj10ratio_dataE
.Ltmp133:                               # EH_LABEL
.LBB0_58:
	movabsq	$-1688849860263936, %rcx        # imm = 0xFFFA000000000000
	orq	%rcx, %rax
	leaq	16(%rsp), %rdi
	movq	%rax, %rbx
	callq	_ZN4jank7runtime3obj10ratio_dataD2Ev
	movq	%rbx, %rax
	jmp	.LBB0_83
.LBB0_59:
	cmpq	%r14, %rax
	jae	.LBB0_95
# %bb.60:
	movq	%rax, 8(%rsp)                   # 8-byte Spill
	addq	$16, %rsi
.LBB0_61:
	movq	%rsi, %rdi
	callq	_ZNK4jank7runtime3obj10ratio_data7to_realEv@PLT
	jmp	.LBB0_127
.LBB0_62:
	addsd	16(%rdi), %xmm1
	jmp	.LBB0_82
.LBB0_63:
	andq	%rax, %rbx
	movzbl	8(%rbx), %ecx
	addl	$-2, %ecx
	cmpl	$6, %ecx
	ja	.LBB0_166
# %bb.64:
	leaq	.LJTI0_3(%rip), %rdx
	movslq	(%rdx,%rcx,4), %rcx
	addq	%rdx, %rcx
	jmpq	*%rcx
.LBB0_65:
	cvtsi2sdq	16(%rbx), %xmm0
	jmp	.LBB0_36
.LBB0_66:
	addq	$16, %rdi
	movsd	%xmm1, 8(%rsp)                  # 8-byte Spill
	jmp	.LBB0_126
.LBB0_67:
	andq	%rax, %rbx
	movzbl	8(%rbx), %ecx
	addl	$-2, %ecx
	cmpl	$6, %ecx
	ja	.LBB0_171
# %bb.68:
	leaq	.LJTI0_5(%rip), %rdx
	movslq	(%rdx,%rcx,4), %rcx
	addq	%rdx, %rcx
	jmpq	*%rcx
.LBB0_69:
	addq	$16, %rsi
	movq	%rsi, 104(%rsp)
	movq	16(%rbx), %rax
	movq	%rax, 112(%rsp)
	leaq	16(%rsp), %rbx
	leaq	104(%rsp), %rsi
	movq	%rbx, %rdi
	xorl	%edx, %edx
	callq	_ZN5boost14multiprecision6numberINS0_8backends15cpp_int_backendILm0ELm0ELNS0_16cpp_integer_typeE1ELNS0_18cpp_int_check_typeE0ESaIyEEELNS0_26expression_template_optionE1EEC2INS0_6detail14add_immediatesES9_xvvEERKNSB_10expressionIT_T0_T1_T2_T3_EEPNSt9enable_ifIXsr3std14is_convertibleINSJ_11result_typeES9_EE5valueEvE4typeE
.Ltmp59:                                # EH_LABEL
	movq	%rbx, %rdi
	callq	_ZN4jank7runtime8make_boxERKN5boost14multiprecision6numberINS2_8backends15cpp_int_backendILm0ELm0ELNS2_16cpp_integer_typeE1ELNS2_18cpp_int_check_typeE0ESaIyEEELNS2_26expression_template_optionE1EEE
.Ltmp60:                                # EH_LABEL
	jmp	.LBB0_38
.LBB0_70:
	movq	%rsi, 104(%rsp)
	addq	$12, %rdi
	movabsq	$68719476736, %rax              # imm = 0x1000000000
	movq	%rax, 88(%rsp)
	xorpd	%xmm0, %xmm0
	movapd	%xmm0, 16(%rsp)
	movapd	%xmm0, 32(%rsp)
	movapd	%xmm0, 48(%rsp)
	movapd	%xmm0, 64(%rsp)
	movq	$0, 77(%rsp)
	leaq	16(%rsp), %rbx
	leaq	104(%rsp), %rdx
	movq	%rdi, %rsi
.LBB0_71:
	movq	%rbx, %rdi
	callq	_ZN5boost14multiprecision11default_ops8eval_addINS0_8backends13cpp_dec_floatILj100EivEES5_dEEvRT_RKT0_RKT1_
.LBB0_72:
	movq	%rbx, %rdi
.LBB0_73:
	callq	_ZN4jank7runtime8make_boxERKN5boost14multiprecision6numberINS2_8backends13cpp_dec_floatILj100EivEELNS2_26expression_template_optionE0EEE
.LBB0_74:
	movq	%rax, %rcx
	movabsq	$-1688849860263936, %rax        # imm = 0xFFFA000000000000
	orq	%rcx, %rax
	jmp	.LBB0_83
.LBB0_75:
	andq	%rax, %rbx
	movzbl	8(%rbx), %ecx
	addl	$-2, %ecx
	cmpl	$6, %ecx
	ja	.LBB0_176
# %bb.76:
	leaq	.LJTI0_4(%rip), %rdx
	movslq	(%rdx,%rcx,4), %rcx
	addq	%rdx, %rcx
	jmpq	*%rcx
.LBB0_77:
	addq	$12, %rsi
	addq	$16, %rbx
	movabsq	$68719476736, %rax              # imm = 0x1000000000
	movq	%rax, 88(%rsp)
	xorpd	%xmm0, %xmm0
	movapd	%xmm0, 16(%rsp)
	movapd	%xmm0, 32(%rsp)
	movapd	%xmm0, 48(%rsp)
	movapd	%xmm0, 64(%rsp)
	movq	$0, 77(%rsp)
	leaq	16(%rsp), %r14
	movq	%r14, %rdi
	movq	%rbx, %rdx
	jmp	.LBB0_121
.LBB0_78:
	movq	%rax, %rdi
	movsd	%xmm1, 8(%rsp)                  # 8-byte Spill
.LBB0_79:
	callq	_ZN4jank7runtime13expect_objectINS0_3obj13small_integerEQsr8behaviorE11object_likeIT_EEENS0_4orefIS4_EENS5_INS0_6objectEEE@PLT
	xorps	%xmm0, %xmm0
	cvtsi2sd	%eax, %xmm0
.LBB0_80:
	movsd	8(%rsp), %xmm1                  # 8-byte Reload
                                        # xmm1 = mem[0],zero
.LBB0_81:
	addsd	%xmm0, %xmm1
.LBB0_82:
	movq	%xmm1, %rax
.LBB0_83:
	addq	$176, %rsp
	.cfi_def_cfa_offset 48
	popq	%rbx
	.cfi_def_cfa_offset 40
	popq	%r12
	.cfi_def_cfa_offset 32
	popq	%r14
	.cfi_def_cfa_offset 24
	popq	%r15
	.cfi_def_cfa_offset 16
	popq	%rbp
	.cfi_def_cfa_offset 8
	retq
.LBB0_84:
	.cfi_def_cfa_offset 224
	andq	%rax, %rbx
	movzbl	8(%rbx), %ecx
	addl	$-2, %ecx
	cmpl	$6, %ecx
	ja	.LBB0_181
# %bb.85:
	leaq	.LJTI0_7(%rip), %rdx
	movslq	(%rdx,%rcx,4), %rcx
	addq	%rdx, %rcx
	jmpq	*%rcx
.LBB0_86:
	movq	16(%rbx), %rdi
	addq	16(%rsi), %rdi
	jmp	.LBB0_17
.LBB0_87:
	andq	%rdi, %rbx
	movzbl	8(%rbx), %ecx
	addl	$-2, %ecx
	cmpl	$6, %ecx
	ja	.LBB0_186
# %bb.88:
	leaq	.LJTI0_6(%rip), %rdx
	movslq	(%rdx,%rcx,4), %rcx
	addq	%rdx, %rcx
	jmpq	*%rcx
.LBB0_89:
	movslq	%eax, %rdi
	addq	16(%rbx), %rdi
	jmp	.LBB0_17
.LBB0_90:
	movq	%rax, %rdi
	movq	%xmm1, 8(%rsp)                  # 8-byte Folded Spill
	callq	_ZN4jank7runtime13expect_objectINS0_3obj10small_realEQsr8behaviorE11object_likeIT_EEENS0_4orefIS4_EENS5_INS0_6objectEEE@PLT
	jmp	.LBB0_127
.LBB0_91:
	andq	%rdi, %rbx
	movzbl	8(%rbx), %eax
	addl	$-2, %eax
	cmpl	$6, %eax
	ja	.LBB0_191
# %bb.92:
	leaq	.LJTI0_2(%rip), %rcx
	movslq	(%rcx,%rax,4), %rax
	addq	%rcx, %rax
	jmpq	*%rax
.LBB0_93:
	cvtsi2sdq	16(%rbx), %xmm1
	jmp	.LBB0_56
.LBB0_94:
	addq	$16, %rdi
	movq	%xmm1, 8(%rsp)                  # 8-byte Folded Spill
	callq	_ZNK4jank7runtime3obj10ratio_data7to_realEv@PLT
	jmp	.LBB0_127
.LBB0_95:
	andq	%rax, %rbx
	movzbl	8(%rbx), %ecx
	addl	$-2, %ecx
	cmpl	$6, %ecx
	ja	.LBB0_196
# %bb.96:
	leaq	.LJTI0_1(%rip), %rdx
	movslq	(%rdx,%rcx,4), %rcx
	addq	%rdx, %rcx
	jmpq	*%rcx
.LBB0_97:
	addq	$16, %rsi
	movq	16(%rbx), %rdx
	leaq	16(%rsp), %rbx
	movq	%rbx, %rdi
	callq	_ZN4jank7runtime3objplIxQsr3stdE13is_integral_vIT_EEENS1_10ratio_dataERKS4_S3_@PLT
.Ltmp3:                                 # EH_LABEL
	movq	%rbx, %rdi
	callq	_ZN4jank7runtime8make_boxERKNS0_3obj10ratio_dataE
.Ltmp4:                                 # EH_LABEL
	jmp	.LBB0_58
.LBB0_98:
	movsd	16(%rsi), %xmm0                 # xmm0 = mem[0],zero
	jmp	.LBB0_110
.LBB0_99:
	movsd	16(%rsi), %xmm0                 # xmm0 = mem[0],zero
	jmp	.LBB0_125
.LBB0_100:
	addq	$16, %rsi
	movsd	16(%rbx), %xmm0                 # xmm0 = mem[0],zero
	movsd	%xmm0, 8(%rsp)                  # 8-byte Spill
	jmp	.LBB0_43
.LBB0_101:
	addq	$16, %rsi
	addq	$12, %rbx
	movabsq	$68719476736, %rax              # imm = 0x1000000000
	movq	%rax, 88(%rsp)
	xorpd	%xmm0, %xmm0
	movapd	%xmm0, 16(%rsp)
	movapd	%xmm0, 32(%rsp)
	movapd	%xmm0, 48(%rsp)
	movapd	%xmm0, 64(%rsp)
	movq	$0, 77(%rsp)
	leaq	16(%rsp), %r14
	movq	%r14, %rdi
	movq	%rsi, %rdx
	jmp	.LBB0_135
.LBB0_102:
	addq	$12, %rsi
	addq	$16, %rbx
	movabsq	$68719476736, %rax              # imm = 0x1000000000
	movq	%rax, 88(%rsp)
	xorpd	%xmm0, %xmm0
	movapd	%xmm0, 16(%rsp)
	movapd	%xmm0, 32(%rsp)
	movapd	%xmm0, 48(%rsp)
	movapd	%xmm0, 64(%rsp)
	movq	$0, 77(%rsp)
	leaq	16(%rsp), %r14
	movq	%r14, %rdi
	movq	%rbx, %rdx
	jmp	.LBB0_136
.LBB0_103:
	movq	%rax, %rdi
	movq	%rsi, %rbx
	callq	_ZN4jank7runtime13expect_objectINS0_3obj13small_integerEQsr8behaviorE11object_likeIT_EEENS0_4orefIS4_EENS5_INS0_6objectEEE@PLT
	cvtsi2sd	%eax, %xmm0
	jmp	.LBB0_110
.LBB0_104:
	addq	$16, %rsi
	addq	$16, %rbx
	movq	%rsi, 104(%rsp)
	movq	%rbx, 112(%rsp)
	leaq	16(%rsp), %rbx
	leaq	104(%rsp), %rsi
	movq	%rbx, %rdi
	xorl	%edx, %edx
	callq	_ZN5boost14multiprecision6numberINS0_8backends15cpp_int_backendILm0ELm0ELNS0_16cpp_integer_typeE1ELNS0_18cpp_int_check_typeE0ESaIyEEELNS0_26expression_template_optionE1EEC2INS0_6detail14add_immediatesES9_S9_vvEERKNSB_10expressionIT_T0_T1_T2_T3_EEPNSt9enable_ifIXsr3std14is_convertibleINSJ_11result_typeES9_EE5valueEvE4typeE
.Ltmp53:                                # EH_LABEL
	movq	%rbx, %rdi
	callq	_ZN4jank7runtime8make_boxERKN5boost14multiprecision6numberINS2_8backends15cpp_int_backendILm0ELm0ELNS2_16cpp_integer_typeE1ELNS2_18cpp_int_check_typeE0ESaIyEEELNS2_26expression_template_optionE1EEE
.Ltmp54:                                # EH_LABEL
	jmp	.LBB0_38
.LBB0_105:
	cvtsi2sdq	16(%rsi), %xmm0
	jmp	.LBB0_110
.LBB0_106:
	cvtsi2sd	%eax, %xmm0
	jmp	.LBB0_110
.LBB0_107:
	addq	$16, %rsi
	addq	$12, %rbx
	leaq	16(%rsp), %r14
	movq	%r14, %rdi
	movq	%rbx, %rdx
	callq	_ZN4jank7runtimeplERKN5boost14multiprecision6numberINS2_8backends15cpp_int_backendILm0ELm0ELNS2_16cpp_integer_typeE1ELNS2_18cpp_int_check_typeE0ESaIyEEELNS2_26expression_template_optionE1EEERKNS3_INS4_13cpp_dec_floatILj100EivEELSA_0EEE@PLT
	movq	%r14, %rdi
	jmp	.LBB0_73
.LBB0_108:
	addq	$12, %rsi
	addq	$16, %rbx
	leaq	16(%rsp), %r14
	movq	%r14, %rdi
	movq	%rbx, %rdx
	callq	_ZN4jank7runtimeplERKN5boost14multiprecision6numberINS2_8backends13cpp_dec_floatILj100EivEELNS2_26expression_template_optionE0EEERKNS3_INS4_15cpp_int_backendILm0ELm0ELNS2_16cpp_integer_typeE1ELNS2_18cpp_int_check_typeE0ESaIyEEELS7_1EEE@PLT
	movq	%r14, %rdi
	jmp	.LBB0_73
.LBB0_109:
	movq	%rax, %rdi
	movq	%rsi, %rbx
	callq	_ZN4jank7runtime13expect_objectINS0_3obj10small_realEQsr8behaviorE11object_likeIT_EEENS0_4orefIS4_EENS5_INS0_6objectEEE@PLT
.LBB0_110:
	addsd	16(%rbx), %xmm0
	movq	%xmm0, %rax
	jmp	.LBB0_83
.LBB0_111:
	movsd	16(%rbx), %xmm1                 # xmm1 = mem[0],zero
	jmp	.LBB0_81
.LBB0_112:
	movq	%rax, %rdi
	movq	%rsi, %rbx
	callq	_ZN4jank7runtime13expect_objectINS0_3obj13small_integerEQsr8behaviorE11object_likeIT_EEENS0_4orefIS4_EENS5_INS0_6objectEEE@PLT
	addq	$16, %rbx
	movq	%rbx, 104(%rsp)
	movl	%eax, 112(%rsp)
	leaq	16(%rsp), %rbx
	leaq	104(%rsp), %rsi
	movq	%rbx, %rdi
	xorl	%edx, %edx
	callq	_ZN5boost14multiprecision6numberINS0_8backends15cpp_int_backendILm0ELm0ELNS0_16cpp_integer_typeE1ELNS0_18cpp_int_check_typeE0ESaIyEEELNS0_26expression_template_optionE1EEC2INS0_6detail14add_immediatesES9_ivvEERKNSB_10expressionIT_T0_T1_T2_T3_EEPNSt9enable_ifIXsr3std14is_convertibleINSJ_11result_typeES9_EE5valueEvE4typeE
.Ltmp56:                                # EH_LABEL
	movq	%rbx, %rdi
	callq	_ZN4jank7runtime8make_boxERKN5boost14multiprecision6numberINS2_8backends15cpp_int_backendILm0ELm0ELNS2_16cpp_integer_typeE1ELNS2_18cpp_int_check_typeE0ESaIyEEELNS2_26expression_template_optionE1EEE
.Ltmp57:                                # EH_LABEL
	jmp	.LBB0_38
.LBB0_113:
	addq	$16, %rbx
	movq	16(%rsi), %rax
	movq	%rax, 104(%rsp)
	movq	%rbx, 112(%rsp)
	leaq	16(%rsp), %rbx
	leaq	104(%rsp), %rsi
	movq	%rbx, %rdi
	xorl	%edx, %edx
	callq	_ZN5boost14multiprecision6numberINS0_8backends15cpp_int_backendILm0ELm0ELNS0_16cpp_integer_typeE1ELNS0_18cpp_int_check_typeE0ESaIyEEELNS0_26expression_template_optionE1EEC2INS0_6detail14add_immediatesExS9_vvEERKNSB_10expressionIT_T0_T1_T2_T3_EEPNSt9enable_ifIXsr3std14is_convertibleINSJ_11result_typeES9_EE5valueEvE4typeE
.Ltmp96:                                # EH_LABEL
	movq	%rbx, %rdi
	callq	_ZN4jank7runtime8make_boxERKN5boost14multiprecision6numberINS2_8backends15cpp_int_backendILm0ELm0ELNS2_16cpp_integer_typeE1ELNS2_18cpp_int_check_typeE0ESaIyEEELNS2_26expression_template_optionE1EEE
.Ltmp97:                                # EH_LABEL
	jmp	.LBB0_38
.LBB0_114:
	addq	$16, %rbx
	movl	%eax, 104(%rsp)
	movq	%rbx, 112(%rsp)
	leaq	16(%rsp), %rbx
	leaq	104(%rsp), %rsi
	movq	%rbx, %rdi
	xorl	%edx, %edx
	callq	_ZN5boost14multiprecision6numberINS0_8backends15cpp_int_backendILm0ELm0ELNS0_16cpp_integer_typeE1ELNS0_18cpp_int_check_typeE0ESaIyEEELNS0_26expression_template_optionE1EEC2INS0_6detail14add_immediatesEiS9_vvEERKNSB_10expressionIT_T0_T1_T2_T3_EEPNSt9enable_ifIXsr3std14is_convertibleINSJ_11result_typeES9_EE5valueEvE4typeE
.Ltmp79:                                # EH_LABEL
	movq	%rbx, %rdi
	callq	_ZN4jank7runtime8make_boxERKN5boost14multiprecision6numberINS2_8backends15cpp_int_backendILm0ELm0ELNS2_16cpp_integer_typeE1ELNS2_18cpp_int_check_typeE0ESaIyEEELNS2_26expression_template_optionE1EEE
.Ltmp80:                                # EH_LABEL
	jmp	.LBB0_38
.LBB0_115:
	movsd	16(%rsi), %xmm0                 # xmm0 = mem[0],zero
	jmp	.LBB0_149
.LBB0_116:
	addq	$16, %rsi
	movsd	16(%rbx), %xmm0                 # xmm0 = mem[0],zero
	movsd	%xmm0, 8(%rsp)                  # 8-byte Spill
	jmp	.LBB0_61
.LBB0_117:
	addq	$12, %rsi
	addq	$12, %rbx
	movabsq	$68719476736, %rax              # imm = 0x1000000000
	movq	%rax, 88(%rsp)
	xorpd	%xmm0, %xmm0
	movapd	%xmm0, 16(%rsp)
	movapd	%xmm0, 32(%rsp)
	movapd	%xmm0, 48(%rsp)
	movapd	%xmm0, 64(%rsp)
	movq	$0, 77(%rsp)
	leaq	16(%rsp), %r14
	movq	%r14, %rdi
	movq	%rbx, %rdx
	callq	_ZN5boost14multiprecision11default_ops8eval_addINS0_8backends13cpp_dec_floatILj100EivEES5_S5_EEvRT_RKT0_RKT1_
	movq	%r14, %rdi
	jmp	.LBB0_73
.LBB0_118:
	movq	%rax, %rdi
	movq	%rsi, %rbx
	callq	_ZN4jank7runtime13expect_objectINS0_3obj13small_integerEQsr8behaviorE11object_likeIT_EEENS0_4orefIS4_EENS5_INS0_6objectEEE@PLT
	addq	$12, %rbx
	movabsq	$68719476736, %rcx              # imm = 0x1000000000
	movq	%rcx, 88(%rsp)
	xorpd	%xmm0, %xmm0
	movapd	%xmm0, 16(%rsp)
	movapd	%xmm0, 32(%rsp)
	movapd	%xmm0, 48(%rsp)
	movapd	%xmm0, 64(%rsp)
	movq	$0, 77(%rsp)
	cltq
	jmp	.LBB0_119
.LBB0_122:
	addq	$16, %rsi
	addq	$12, %rbx
	movabsq	$68719476736, %rax              # imm = 0x1000000000
	movq	%rax, 88(%rsp)
	xorpd	%xmm0, %xmm0
	movapd	%xmm0, 16(%rsp)
	movapd	%xmm0, 32(%rsp)
	movapd	%xmm0, 48(%rsp)
	movapd	%xmm0, 64(%rsp)
	movq	$0, 77(%rsp)
	leaq	16(%rsp), %r14
	movq	%r14, %rdi
	movq	%rsi, %rdx
	jmp	.LBB0_120
.LBB0_123:
	addq	$12, %rbx
	movabsq	$68719476736, %rcx              # imm = 0x1000000000
	movq	%rcx, 88(%rsp)
	xorpd	%xmm0, %xmm0
	movapd	%xmm0, 16(%rsp)
	movapd	%xmm0, 32(%rsp)
	movapd	%xmm0, 48(%rsp)
	movapd	%xmm0, 64(%rsp)
	movq	$0, 77(%rsp)
	cltq
.LBB0_119:
	movq	%rax, 104(%rsp)
	leaq	16(%rsp), %r14
	leaq	104(%rsp), %rdx
	movq	%r14, %rdi
.LBB0_120:
	movq	%rbx, %rsi
.LBB0_121:
	callq	_ZN5boost14multiprecision11default_ops8eval_addINS0_8backends13cpp_dec_floatILj100EivEES5_xEEvRT_RKT0_RKT1_
	movq	%r14, %rdi
	jmp	.LBB0_73
.LBB0_124:
	movq	%rax, %rdi
	movq	%rsi, %rbx
	callq	_ZN4jank7runtime13expect_objectINS0_3obj10small_realEQsr8behaviorE11object_likeIT_EEENS0_4orefIS4_EENS5_INS0_6objectEEE@PLT
.LBB0_125:
	movsd	%xmm0, 8(%rsp)                  # 8-byte Spill
	addq	$16, %rbx
	movq	%rbx, %rdi
.LBB0_126:
	callq	_ZN4jank7runtime3obj11big_integer6to_f64ERKN5boost14multiprecision6numberINS4_8backends15cpp_int_backendILm0ELm0ELNS4_16cpp_integer_typeE1ELNS4_18cpp_int_check_typeE0ESaIyEEELNS4_26expression_template_optionE1EEE@PLT
.LBB0_127:
	addsd	8(%rsp), %xmm0                  # 8-byte Folded Reload
	movq	%xmm0, %rax
	jmp	.LBB0_83
.LBB0_128:
	addq	$16, %rbx
	movq	%rbx, %rdi
	movsd	%xmm0, 8(%rsp)                  # 8-byte Spill
	callq	_ZN4jank7runtime3obj11big_integer6to_f64ERKN5boost14multiprecision6numberINS4_8backends15cpp_int_backendILm0ELm0ELNS4_16cpp_integer_typeE1ELNS4_18cpp_int_check_typeE0ESaIyEEELNS4_26expression_template_optionE1EEE@PLT
	jmp	.LBB0_80
.LBB0_129:
	movq	%rax, %rdi
	movq	%rsi, %rbx
	callq	_ZN4jank7runtime13expect_objectINS0_3obj13small_integerEQsr8behaviorE11object_likeIT_EEENS0_4orefIS4_EENS5_INS0_6objectEEE@PLT
	movslq	%eax, %rdi
	addq	16(%rbx), %rdi
	jmp	.LBB0_17
.LBB0_130:
	movq	%rax, %rbx
	callq	_ZN4jank7runtime13expect_objectINS0_3obj13small_integerEQsr8behaviorE11object_likeIT_EEENS0_4orefIS4_EENS5_INS0_6objectEEE@PLT
                                        # kill: def $eax killed $eax def $rax
	addl	%ebx, %eax
	orq	%r12, %rax
	jmp	.LBB0_83
.LBB0_131:
	addq	$16, %rsi
	addq	$16, %rbx
	movq	%rsi, %rdi
	movq	%rbx, %rsi
	callq	_ZN4jank7runtime3objplERKN5boost14multiprecision6numberINS3_8backends15cpp_int_backendILm0ELm0ELNS3_16cpp_integer_typeE1ELNS3_18cpp_int_check_typeE0ESaIyEEELNS3_26expression_template_optionE1EEERKNS1_10ratio_dataE@PLT
	jmp	.LBB0_74
.LBB0_132:
	addq	$16, %rsi
	addq	$16, %rbx
	movq	%rsi, %rdi
	movq	%rbx, %rsi
	callq	_ZN4jank7runtime3objplERKNS1_10ratio_dataERKN5boost14multiprecision6numberINS6_8backends15cpp_int_backendILm0ELm0ELNS6_16cpp_integer_typeE1ELNS6_18cpp_int_check_typeE0ESaIyEEELNS6_26expression_template_optionE1EEE@PLT
	jmp	.LBB0_74
.LBB0_133:
	movq	%rax, %rdi
	movq	%rsi, %rbx
	callq	_ZN4jank7runtime13expect_objectINS0_3obj10small_realEQsr8behaviorE11object_likeIT_EEENS0_4orefIS4_EENS5_INS0_6objectEEE@PLT
.LBB0_134:
	movsd	%xmm0, 104(%rsp)
	addq	$12, %rbx
	movabsq	$68719476736, %rax              # imm = 0x1000000000
	movq	%rax, 88(%rsp)
	xorpd	%xmm0, %xmm0
	movapd	%xmm0, 16(%rsp)
	movapd	%xmm0, 32(%rsp)
	movapd	%xmm0, 48(%rsp)
	movapd	%xmm0, 64(%rsp)
	movq	$0, 77(%rsp)
	leaq	16(%rsp), %r14
	leaq	104(%rsp), %rdx
	movq	%r14, %rdi
.LBB0_135:
	movq	%rbx, %rsi
.LBB0_136:
	callq	_ZN5boost14multiprecision11default_ops8eval_addINS0_8backends13cpp_dec_floatILj100EivEES5_dEEvRT_RKT0_RKT1_
	movq	%r14, %rdi
	jmp	.LBB0_73
.LBB0_138:
	addq	$12, %rsi
	addq	$16, %rbx
	leaq	16(%rsp), %r14
	movq	%r14, %rdi
	movq	%rbx, %rdx
	callq	_ZN4jank7runtime3objplERKN5boost14multiprecision6numberINS3_8backends13cpp_dec_floatILj100EivEELNS3_26expression_template_optionE0EEERKNS1_10ratio_dataE@PLT
	movq	%r14, %rdi
	jmp	.LBB0_73
.LBB0_139:
	addq	$16, %rsi
	addq	$12, %rbx
	leaq	16(%rsp), %r14
	movq	%r14, %rdi
	movq	%rbx, %rdx
	callq	_ZN4jank7runtime3objplERKNS1_10ratio_dataERKN5boost14multiprecision6numberINS6_8backends13cpp_dec_floatILj100EivEELNS6_26expression_template_optionE0EEE@PLT
	movq	%r14, %rdi
	jmp	.LBB0_73
.LBB0_140:
	movq	%rax, %rdi
	movq	%rsi, %rbx
	callq	_ZN4jank7runtime13expect_objectINS0_3obj10small_realEQsr8behaviorE11object_likeIT_EEENS0_4orefIS4_EENS5_INS0_6objectEEE@PLT
	cvtsi2sdq	16(%rbx), %xmm1
	jmp	.LBB0_81
.LBB0_141:
	movq	%rax, %rbx
	jmp	.LBB0_53
.LBB0_142:
	movsd	%xmm0, 8(%rsp)                  # 8-byte Spill
	jmp	.LBB0_79
.LBB0_143:
	movq	16(%rsi), %rsi
	addq	$16, %rbx
	leaq	16(%rsp), %r14
	movq	%r14, %rdi
	movq	%rbx, %rdx
	callq	_ZN4jank7runtime3objplIxQsr3stdE13is_integral_vIT_EEENS1_10ratio_dataES3_RKS4_@PLT
.Ltmp93:                                # EH_LABEL
	movq	%r14, %rdi
	callq	_ZN4jank7runtime8make_boxERKNS0_3obj10ratio_dataE
.Ltmp94:                                # EH_LABEL
	jmp	.LBB0_58
.LBB0_144:
	addq	$16, %rbx
	leaq	16(%rsp), %r14
	movq	%r14, %rdi
	movl	%eax, %esi
	movq	%rbx, %rdx
	callq	_ZN4jank7runtime3objplIiQsr3stdE13is_integral_vIT_EEENS1_10ratio_dataES3_RKS4_@PLT
.Ltmp76:                                # EH_LABEL
	movq	%r14, %rdi
	callq	_ZN4jank7runtime8make_boxERKNS0_3obj10ratio_dataE
.Ltmp77:                                # EH_LABEL
	jmp	.LBB0_58
.LBB0_145:
	movq	%rax, %rdi
	movq	%rsi, %rbx
	callq	_ZN4jank7runtime13expect_objectINS0_3obj13small_integerEQsr8behaviorE11object_likeIT_EEENS0_4orefIS4_EENS5_INS0_6objectEEE@PLT
	addq	$16, %rbx
	leaq	16(%rsp), %r14
	movq	%r14, %rdi
	movq	%rbx, %rsi
	movl	%eax, %edx
	callq	_ZN4jank7runtime3objplIiQsr3stdE13is_integral_vIT_EEENS1_10ratio_dataERKS4_S3_@PLT
.Ltmp0:                                 # EH_LABEL
	movq	%r14, %rdi
	callq	_ZN4jank7runtime8make_boxERKNS0_3obj10ratio_dataE
.Ltmp1:                                 # EH_LABEL
	jmp	.LBB0_58
.LBB0_146:
	movsd	%xmm0, 8(%rsp)                  # 8-byte Spill
	callq	_ZN4jank7runtime13expect_objectINS0_3obj10small_realEQsr8behaviorE11object_likeIT_EEENS0_4orefIS4_EENS5_INS0_6objectEEE@PLT
	jmp	.LBB0_80
.LBB0_147:
	addq	$16, %rbx
	movq	%rbx, %rdi
	movsd	%xmm0, 8(%rsp)                  # 8-byte Spill
	callq	_ZNK4jank7runtime3obj10ratio_data7to_realEv@PLT
	jmp	.LBB0_80
.LBB0_148:
	movq	%rax, %rdi
	movq	%rsi, %rbx
	callq	_ZN4jank7runtime13expect_objectINS0_3obj10small_realEQsr8behaviorE11object_likeIT_EEENS0_4orefIS4_EENS5_INS0_6objectEEE@PLT
.LBB0_149:
	movsd	%xmm0, 8(%rsp)                  # 8-byte Spill
	addq	$16, %rbx
	movq	%rbx, %rdi
	callq	_ZNK4jank7runtime3obj10ratio_data7to_realEv@PLT
	jmp	.LBB0_127
.LBB0_150:
	addq	$16, %rsi
	addq	$16, %rbx
	movq	%rsi, %rdi
	movq	%rbx, %rsi
	callq	_ZN4jank7runtime3objplERKNS1_10ratio_dataES4_@PLT
	jmp	.LBB0_83
.LBB0_151:
	movl	$16, %edi
	callq	__cxa_allocate_exception@PLT
	movq	%rax, %r14
.Ltmp110:                               # EH_LABEL
	leaq	136(%rsp), %rdi
	leaq	168(%rsp), %rsi
	callq	_ZNK4jank7runtime4orefINS0_6objectEE14to_code_stringEv
.Ltmp111:                               # EH_LABEL
# %bb.152:
	leaq	.L.str.28(%rip), %rsi
	leaq	104(%rsp), %rbx
	leaq	136(%rsp), %rdx
	movq	%rbx, %rdi
	callq	_ZN3jtlplEPKcRKNS_16immutable_stringE
.Ltmp113:                               # EH_LABEL
	leaq	16(%rsp), %rdi
	movq	%rbx, %rsi
	callq	_ZNK3jtl16immutable_stringcvNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEEEv
.Ltmp114:                               # EH_LABEL
# %bb.153:
	movb	$1, %bpl
.Ltmp116:                               # EH_LABEL
	leaq	16(%rsp), %rsi
	movq	%r14, %rdi
	callq	_ZNSt13runtime_errorC1ERKNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEE@PLT
.Ltmp117:                               # EH_LABEL
# %bb.154:
	xorl	%ebp, %ebp
.Ltmp118:                               # EH_LABEL
	movq	_ZTISt13runtime_error@GOTPCREL(%rip), %rsi
	movq	_ZNSt13runtime_errorD1Ev@GOTPCREL(%rip), %rdx
	movq	%r14, %rdi
	callq	__cxa_throw@PLT
.Ltmp119:                               # EH_LABEL
# %bb.155:
.LBB0_156:
	movl	$16, %edi
	callq	__cxa_allocate_exception@PLT
	movq	%rax, %r14
.Ltmp138:                               # EH_LABEL
	leaq	136(%rsp), %rdi
	leaq	96(%rsp), %rsi
	callq	_ZNK4jank7runtime4orefINS0_6objectEE14to_code_stringEv
.Ltmp139:                               # EH_LABEL
# %bb.157:
	leaq	.L.str.28(%rip), %rsi
	leaq	104(%rsp), %rbx
	leaq	136(%rsp), %rdx
	movq	%rbx, %rdi
	callq	_ZN3jtlplEPKcRKNS_16immutable_stringE
.Ltmp141:                               # EH_LABEL
	leaq	16(%rsp), %rdi
	movq	%rbx, %rsi
	callq	_ZNK3jtl16immutable_stringcvNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEEEv
.Ltmp142:                               # EH_LABEL
# %bb.158:
	movb	$1, %bpl
.Ltmp144:                               # EH_LABEL
	leaq	16(%rsp), %rsi
	movq	%r14, %rdi
	callq	_ZNSt13runtime_errorC1ERKNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEE@PLT
.Ltmp145:                               # EH_LABEL
# %bb.159:
	xorl	%ebp, %ebp
.Ltmp146:                               # EH_LABEL
	movq	_ZTISt13runtime_error@GOTPCREL(%rip), %rsi
	movq	_ZNSt13runtime_errorD1Ev@GOTPCREL(%rip), %rdx
	movq	%r14, %rdi
	callq	__cxa_throw@PLT
.Ltmp147:                               # EH_LABEL
# %bb.160:
.LBB0_161:
	movl	$16, %edi
	callq	__cxa_allocate_exception@PLT
	movq	%rax, %r14
.Ltmp121:                               # EH_LABEL
	leaq	136(%rsp), %rdi
	leaq	96(%rsp), %rsi
	callq	_ZNK4jank7runtime4orefINS0_6objectEE14to_code_stringEv
.Ltmp122:                               # EH_LABEL
# %bb.162:
	leaq	.L.str.28(%rip), %rsi
	leaq	104(%rsp), %rbx
	leaq	136(%rsp), %rdx
	movq	%rbx, %rdi
	callq	_ZN3jtlplEPKcRKNS_16immutable_stringE
.Ltmp124:                               # EH_LABEL
	leaq	16(%rsp), %rdi
	movq	%rbx, %rsi
	callq	_ZNK3jtl16immutable_stringcvNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEEEv
.Ltmp125:                               # EH_LABEL
# %bb.163:
	movb	$1, %bpl
.Ltmp127:                               # EH_LABEL
	leaq	16(%rsp), %rsi
	movq	%r14, %rdi
	callq	_ZNSt13runtime_errorC1ERKNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEE@PLT
.Ltmp128:                               # EH_LABEL
# %bb.164:
	xorl	%ebp, %ebp
.Ltmp129:                               # EH_LABEL
	movq	_ZTISt13runtime_error@GOTPCREL(%rip), %rsi
	movq	_ZNSt13runtime_errorD1Ev@GOTPCREL(%rip), %rdx
	movq	%r14, %rdi
	callq	__cxa_throw@PLT
.Ltmp130:                               # EH_LABEL
# %bb.165:
.LBB0_166:
	movl	$16, %edi
	callq	__cxa_allocate_exception@PLT
	movq	%rax, %r14
.Ltmp31:                                # EH_LABEL
	leaq	136(%rsp), %rdi
	leaq	96(%rsp), %rsi
	callq	_ZNK4jank7runtime4orefINS0_6objectEE14to_code_stringEv
.Ltmp32:                                # EH_LABEL
# %bb.167:
	leaq	.L.str.28(%rip), %rsi
	leaq	104(%rsp), %rbx
	leaq	136(%rsp), %rdx
	movq	%rbx, %rdi
	callq	_ZN3jtlplEPKcRKNS_16immutable_stringE
.Ltmp34:                                # EH_LABEL
	leaq	16(%rsp), %rdi
	movq	%rbx, %rsi
	callq	_ZNK3jtl16immutable_stringcvNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEEEv
.Ltmp35:                                # EH_LABEL
# %bb.168:
	movb	$1, %bpl
.Ltmp37:                                # EH_LABEL
	leaq	16(%rsp), %rsi
	movq	%r14, %rdi
	callq	_ZNSt13runtime_errorC1ERKNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEE@PLT
.Ltmp38:                                # EH_LABEL
# %bb.169:
	xorl	%ebp, %ebp
.Ltmp39:                                # EH_LABEL
	movq	_ZTISt13runtime_error@GOTPCREL(%rip), %rsi
	movq	_ZNSt13runtime_errorD1Ev@GOTPCREL(%rip), %rdx
	movq	%r14, %rdi
	callq	__cxa_throw@PLT
.Ltmp40:                                # EH_LABEL
# %bb.170:
.LBB0_171:
	movl	$16, %edi
	callq	__cxa_allocate_exception@PLT
	movq	%rax, %r14
.Ltmp62:                                # EH_LABEL
	leaq	136(%rsp), %rdi
	leaq	96(%rsp), %rsi
	callq	_ZNK4jank7runtime4orefINS0_6objectEE14to_code_stringEv
.Ltmp63:                                # EH_LABEL
# %bb.172:
	leaq	.L.str.28(%rip), %rsi
	leaq	104(%rsp), %rbx
	leaq	136(%rsp), %rdx
	movq	%rbx, %rdi
	callq	_ZN3jtlplEPKcRKNS_16immutable_stringE
.Ltmp65:                                # EH_LABEL
	leaq	16(%rsp), %rdi
	movq	%rbx, %rsi
	callq	_ZNK3jtl16immutable_stringcvNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEEEv
.Ltmp66:                                # EH_LABEL
# %bb.173:
	movb	$1, %bpl
.Ltmp68:                                # EH_LABEL
	leaq	16(%rsp), %rsi
	movq	%r14, %rdi
	callq	_ZNSt13runtime_errorC1ERKNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEE@PLT
.Ltmp69:                                # EH_LABEL
# %bb.174:
	xorl	%ebp, %ebp
.Ltmp70:                                # EH_LABEL
	movq	_ZTISt13runtime_error@GOTPCREL(%rip), %rsi
	movq	_ZNSt13runtime_errorD1Ev@GOTPCREL(%rip), %rdx
	movq	%r14, %rdi
	callq	__cxa_throw@PLT
.Ltmp71:                                # EH_LABEL
# %bb.175:
.LBB0_176:
	movl	$16, %edi
	callq	__cxa_allocate_exception@PLT
	movq	%rax, %r14
.Ltmp42:                                # EH_LABEL
	leaq	136(%rsp), %rdi
	leaq	96(%rsp), %rsi
	callq	_ZNK4jank7runtime4orefINS0_6objectEE14to_code_stringEv
.Ltmp43:                                # EH_LABEL
# %bb.177:
	leaq	.L.str.28(%rip), %rsi
	leaq	104(%rsp), %rbx
	leaq	136(%rsp), %rdx
	movq	%rbx, %rdi
	callq	_ZN3jtlplEPKcRKNS_16immutable_stringE
.Ltmp45:                                # EH_LABEL
	leaq	16(%rsp), %rdi
	movq	%rbx, %rsi
	callq	_ZNK3jtl16immutable_stringcvNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEEEv
.Ltmp46:                                # EH_LABEL
# %bb.178:
	movb	$1, %bpl
.Ltmp48:                                # EH_LABEL
	leaq	16(%rsp), %rsi
	movq	%r14, %rdi
	callq	_ZNSt13runtime_errorC1ERKNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEE@PLT
.Ltmp49:                                # EH_LABEL
# %bb.179:
	xorl	%ebp, %ebp
.Ltmp50:                                # EH_LABEL
	movq	_ZTISt13runtime_error@GOTPCREL(%rip), %rsi
	movq	_ZNSt13runtime_errorD1Ev@GOTPCREL(%rip), %rdx
	movq	%r14, %rdi
	callq	__cxa_throw@PLT
.Ltmp51:                                # EH_LABEL
# %bb.180:
.LBB0_181:
	movl	$16, %edi
	callq	__cxa_allocate_exception@PLT
	movq	%rax, %r14
.Ltmp99:                                # EH_LABEL
	leaq	136(%rsp), %rdi
	leaq	96(%rsp), %rsi
	callq	_ZNK4jank7runtime4orefINS0_6objectEE14to_code_stringEv
.Ltmp100:                               # EH_LABEL
# %bb.182:
	leaq	.L.str.28(%rip), %rsi
	leaq	104(%rsp), %rbx
	leaq	136(%rsp), %rdx
	movq	%rbx, %rdi
	callq	_ZN3jtlplEPKcRKNS_16immutable_stringE
.Ltmp102:                               # EH_LABEL
	leaq	16(%rsp), %rdi
	movq	%rbx, %rsi
	callq	_ZNK3jtl16immutable_stringcvNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEEEv
.Ltmp103:                               # EH_LABEL
# %bb.183:
	movb	$1, %bpl
.Ltmp105:                               # EH_LABEL
	leaq	16(%rsp), %rsi
	movq	%r14, %rdi
	callq	_ZNSt13runtime_errorC1ERKNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEE@PLT
.Ltmp106:                               # EH_LABEL
# %bb.184:
	xorl	%ebp, %ebp
.Ltmp107:                               # EH_LABEL
	movq	_ZTISt13runtime_error@GOTPCREL(%rip), %rsi
	movq	_ZNSt13runtime_errorD1Ev@GOTPCREL(%rip), %rdx
	movq	%r14, %rdi
	callq	__cxa_throw@PLT
.Ltmp108:                               # EH_LABEL
# %bb.185:
.LBB0_186:
	movl	$16, %edi
	callq	__cxa_allocate_exception@PLT
	movq	%rax, %r14
.Ltmp82:                                # EH_LABEL
	leaq	136(%rsp), %rdi
	leaq	96(%rsp), %rsi
	callq	_ZNK4jank7runtime4orefINS0_6objectEE14to_code_stringEv
.Ltmp83:                                # EH_LABEL
# %bb.187:
	leaq	.L.str.28(%rip), %rsi
	leaq	104(%rsp), %rbx
	leaq	136(%rsp), %rdx
	movq	%rbx, %rdi
	callq	_ZN3jtlplEPKcRKNS_16immutable_stringE
.Ltmp85:                                # EH_LABEL
	leaq	16(%rsp), %rdi
	movq	%rbx, %rsi
	callq	_ZNK3jtl16immutable_stringcvNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEEEv
.Ltmp86:                                # EH_LABEL
# %bb.188:
	movb	$1, %bpl
.Ltmp88:                                # EH_LABEL
	leaq	16(%rsp), %rsi
	movq	%r14, %rdi
	callq	_ZNSt13runtime_errorC1ERKNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEE@PLT
.Ltmp89:                                # EH_LABEL
# %bb.189:
	xorl	%ebp, %ebp
.Ltmp90:                                # EH_LABEL
	movq	_ZTISt13runtime_error@GOTPCREL(%rip), %rsi
	movq	_ZNSt13runtime_errorD1Ev@GOTPCREL(%rip), %rdx
	movq	%r14, %rdi
	callq	__cxa_throw@PLT
.Ltmp91:                                # EH_LABEL
# %bb.190:
.LBB0_191:
	movl	$16, %edi
	callq	__cxa_allocate_exception@PLT
	movq	%rax, %r14
.Ltmp20:                                # EH_LABEL
	leaq	136(%rsp), %rdi
	leaq	96(%rsp), %rsi
	callq	_ZNK4jank7runtime4orefINS0_6objectEE14to_code_stringEv
.Ltmp21:                                # EH_LABEL
# %bb.192:
	leaq	.L.str.28(%rip), %rsi
	leaq	104(%rsp), %rbx
	leaq	136(%rsp), %rdx
	movq	%rbx, %rdi
	callq	_ZN3jtlplEPKcRKNS_16immutable_stringE
.Ltmp23:                                # EH_LABEL
	leaq	16(%rsp), %rdi
	movq	%rbx, %rsi
	callq	_ZNK3jtl16immutable_stringcvNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEEEv
.Ltmp24:                                # EH_LABEL
# %bb.193:
	movb	$1, %bpl
.Ltmp26:                                # EH_LABEL
	leaq	16(%rsp), %rsi
	movq	%r14, %rdi
	callq	_ZNSt13runtime_errorC1ERKNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEE@PLT
.Ltmp27:                                # EH_LABEL
# %bb.194:
	xorl	%ebp, %ebp
.Ltmp28:                                # EH_LABEL
	movq	_ZTISt13runtime_error@GOTPCREL(%rip), %rsi
	movq	_ZNSt13runtime_errorD1Ev@GOTPCREL(%rip), %rdx
	movq	%r14, %rdi
	callq	__cxa_throw@PLT
.Ltmp29:                                # EH_LABEL
# %bb.195:
.LBB0_196:
	movl	$16, %edi
	callq	__cxa_allocate_exception@PLT
	movq	%rax, %r14
.Ltmp6:                                 # EH_LABEL
	leaq	136(%rsp), %rdi
	leaq	96(%rsp), %rsi
	callq	_ZNK4jank7runtime4orefINS0_6objectEE14to_code_stringEv
.Ltmp7:                                 # EH_LABEL
# %bb.197:
	leaq	.L.str.28(%rip), %rsi
	leaq	104(%rsp), %rbx
	leaq	136(%rsp), %rdx
	movq	%rbx, %rdi
	callq	_ZN3jtlplEPKcRKNS_16immutable_stringE
.Ltmp9:                                 # EH_LABEL
	leaq	16(%rsp), %rdi
	movq	%rbx, %rsi
	callq	_ZNK3jtl16immutable_stringcvNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEEEv
.Ltmp10:                                # EH_LABEL
# %bb.198:
	movb	$1, %bpl
.Ltmp12:                                # EH_LABEL
	leaq	16(%rsp), %rsi
	movq	%r14, %rdi
	callq	_ZNSt13runtime_errorC1ERKNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEE@PLT
.Ltmp13:                                # EH_LABEL
# %bb.199:
	xorl	%ebp, %ebp
.Ltmp14:                                # EH_LABEL
	movq	_ZTISt13runtime_error@GOTPCREL(%rip), %rsi
	movq	_ZNSt13runtime_errorD1Ev@GOTPCREL(%rip), %rdx
	movq	%r14, %rdi
	callq	__cxa_throw@PLT
.Ltmp15:                                # EH_LABEL
# %bb.200:
.LBB0_201:
.Ltmp16:                                # EH_LABEL
	jmp	.LBB0_237
.LBB0_202:
.Ltmp11:                                # EH_LABEL
	jmp	.LBB0_241
.LBB0_203:
.Ltmp30:                                # EH_LABEL
	jmp	.LBB0_237
.LBB0_204:
.Ltmp25:                                # EH_LABEL
	jmp	.LBB0_241
.LBB0_205:
.Ltmp92:                                # EH_LABEL
	jmp	.LBB0_237
.LBB0_206:
.Ltmp87:                                # EH_LABEL
	jmp	.LBB0_241
.LBB0_207:
.Ltmp109:                               # EH_LABEL
	jmp	.LBB0_237
.LBB0_208:
.Ltmp104:                               # EH_LABEL
	jmp	.LBB0_241
.LBB0_209:
.Ltmp52:                                # EH_LABEL
	jmp	.LBB0_237
.LBB0_210:
.Ltmp47:                                # EH_LABEL
	jmp	.LBB0_241
.LBB0_211:
.Ltmp72:                                # EH_LABEL
	jmp	.LBB0_237
.LBB0_212:
.Ltmp67:                                # EH_LABEL
	jmp	.LBB0_241
.LBB0_213:
.Ltmp41:                                # EH_LABEL
	jmp	.LBB0_237
.LBB0_214:
.Ltmp36:                                # EH_LABEL
	jmp	.LBB0_241
.LBB0_215:
.Ltmp8:                                 # EH_LABEL
	jmp	.LBB0_253
.LBB0_216:
.Ltmp22:                                # EH_LABEL
	jmp	.LBB0_253
.LBB0_217:
.Ltmp84:                                # EH_LABEL
	jmp	.LBB0_253
.LBB0_218:
.Ltmp101:                               # EH_LABEL
	jmp	.LBB0_253
.LBB0_219:
.Ltmp44:                                # EH_LABEL
	jmp	.LBB0_253
.LBB0_220:
.Ltmp64:                                # EH_LABEL
	jmp	.LBB0_253
.LBB0_221:
.Ltmp33:                                # EH_LABEL
	jmp	.LBB0_253
.LBB0_222:
.Ltmp2:                                 # EH_LABEL
	jmp	.LBB0_246
.LBB0_223:
.Ltmp78:                                # EH_LABEL
	jmp	.LBB0_246
.LBB0_224:
.Ltmp95:                                # EH_LABEL
	jmp	.LBB0_246
.LBB0_225:
.Ltmp81:                                # EH_LABEL
	jmp	.LBB0_248
.LBB0_226:
.Ltmp98:                                # EH_LABEL
	jmp	.LBB0_248
.LBB0_227:
.Ltmp58:                                # EH_LABEL
	jmp	.LBB0_248
.LBB0_228:
.Ltmp55:                                # EH_LABEL
	jmp	.LBB0_248
.LBB0_229:
.Ltmp5:                                 # EH_LABEL
	jmp	.LBB0_246
.LBB0_230:
.Ltmp61:                                # EH_LABEL
	jmp	.LBB0_248
.LBB0_231:
.Ltmp131:                               # EH_LABEL
	jmp	.LBB0_237
.LBB0_232:
.Ltmp126:                               # EH_LABEL
	jmp	.LBB0_241
.LBB0_233:
.Ltmp148:                               # EH_LABEL
	jmp	.LBB0_237
.LBB0_234:
.Ltmp123:                               # EH_LABEL
	jmp	.LBB0_253
.LBB0_235:
.Ltmp143:                               # EH_LABEL
	jmp	.LBB0_241
.LBB0_236:
.Ltmp120:                               # EH_LABEL
.LBB0_237:
	movq	%rax, %rbx
	movq	16(%rsp), %rdi
	leaq	32(%rsp), %rax
	cmpq	%rax, %rdi
	je	.LBB0_242
# %bb.238:
	movq	32(%rsp), %rsi
	incq	%rsi
	callq	_ZdlPvm@PLT
	jmp	.LBB0_242
.LBB0_239:
.Ltmp140:                               # EH_LABEL
	jmp	.LBB0_253
.LBB0_240:
.Ltmp115:                               # EH_LABEL
.LBB0_241:
	movq	%rax, %rbx
	movb	$1, %bpl
.LBB0_242:
	leaq	104(%rsp), %rdi
	callq	_ZN3jtl16immutable_stringD2Ev
	leaq	136(%rsp), %rdi
	callq	_ZN3jtl16immutable_stringD2Ev
	testb	%bpl, %bpl
	je	.LBB0_251
	jmp	.LBB0_254
.LBB0_243:
.Ltmp134:                               # EH_LABEL
	jmp	.LBB0_246
.LBB0_244:
.Ltmp137:                               # EH_LABEL
	jmp	.LBB0_248
.LBB0_245:
.Ltmp19:                                # EH_LABEL
.LBB0_246:
	movq	%rax, %rbx
	leaq	16(%rsp), %rdi
	callq	_ZN4jank7runtime3obj10ratio_dataD2Ev
	movq	%rbx, %rdi
	callq	_Unwind_Resume@PLT
.LBB0_247:
.Ltmp75:                                # EH_LABEL
.LBB0_248:
	movq	%rax, %rbx
	cmpb	$0, 41(%rsp)
	jne	.LBB0_251
# %bb.249:
	cmpb	$0, 42(%rsp)
	jne	.LBB0_251
# %bb.250:
	movq	16(%rsp), %rsi
	movq	24(%rsp), %rdi
	shlq	$3, %rsi
	callq	_ZdlPvm@PLT
.LBB0_251:
	movq	%rbx, %rdi
	callq	_Unwind_Resume@PLT
.LBB0_252:
.Ltmp112:                               # EH_LABEL
.LBB0_253:
	movq	%rax, %rbx
.LBB0_254:
	movq	%r14, %rdi
	callq	__cxa_free_exception@PLT
	movq	%rbx, %rdi
	callq	_Unwind_Resume@PLT
.Lfunc_end0:
	.size	layers_core$add_10_2, .Lfunc_end0-layers_core$add_10_2
	.size	.Llayers_core$add_10_2$local, .Lfunc_end0-layers_core$add_10_2
	.cfi_endproc
	.section	".rodata.layers_core$add_10_2","a",@progbits
	.p2align	2, 0x0
.LJTI0_0:
	.long	.LBB0_10-.LJTI0_0
	.long	.LBB0_27-.LJTI0_0
	.long	.LBB0_23-.LJTI0_0
	.long	.LBB0_25-.LJTI0_0
	.long	.LBB0_21-.LJTI0_0
	.long	.LBB0_29-.LJTI0_0
	.long	.LBB0_31-.LJTI0_0
.LJTI0_1:
	.long	.LBB0_97-.LJTI0_1
	.long	.LBB0_145-.LJTI0_1
	.long	.LBB0_132-.LJTI0_1
	.long	.LBB0_139-.LJTI0_1
	.long	.LBB0_116-.LJTI0_1
	.long	.LBB0_148-.LJTI0_1
	.long	.LBB0_150-.LJTI0_1
.LJTI0_2:
	.long	.LBB0_93-.LJTI0_2
	.long	.LBB0_142-.LJTI0_2
	.long	.LBB0_128-.LJTI0_2
	.long	.LBB0_134-.LJTI0_2
	.long	.LBB0_111-.LJTI0_2
	.long	.LBB0_146-.LJTI0_2
	.long	.LBB0_147-.LJTI0_2
.LJTI0_3:
	.long	.LBB0_65-.LJTI0_3
	.long	.LBB0_103-.LJTI0_3
	.long	.LBB0_99-.LJTI0_3
	.long	.LBB0_101-.LJTI0_3
	.long	.LBB0_98-.LJTI0_3
	.long	.LBB0_109-.LJTI0_3
	.long	.LBB0_115-.LJTI0_3
.LJTI0_4:
	.long	.LBB0_77-.LJTI0_4
	.long	.LBB0_118-.LJTI0_4
	.long	.LBB0_108-.LJTI0_4
	.long	.LBB0_117-.LJTI0_4
	.long	.LBB0_102-.LJTI0_4
	.long	.LBB0_133-.LJTI0_4
	.long	.LBB0_138-.LJTI0_4
.LJTI0_5:
	.long	.LBB0_69-.LJTI0_5
	.long	.LBB0_112-.LJTI0_5
	.long	.LBB0_104-.LJTI0_5
	.long	.LBB0_107-.LJTI0_5
	.long	.LBB0_100-.LJTI0_5
	.long	.LBB0_124-.LJTI0_5
	.long	.LBB0_131-.LJTI0_5
.LJTI0_6:
	.long	.LBB0_89-.LJTI0_6
	.long	.LBB0_130-.LJTI0_6
	.long	.LBB0_114-.LJTI0_6
	.long	.LBB0_123-.LJTI0_6
	.long	.LBB0_106-.LJTI0_6
	.long	.LBB0_141-.LJTI0_6
	.long	.LBB0_144-.LJTI0_6
.LJTI0_7:
	.long	.LBB0_86-.LJTI0_7
	.long	.LBB0_129-.LJTI0_7
	.long	.LBB0_113-.LJTI0_7
	.long	.LBB0_122-.LJTI0_7
	.long	.LBB0_105-.LJTI0_7
	.long	.LBB0_140-.LJTI0_7
	.long	.LBB0_143-.LJTI0_7
.LJTI0_8:
	.long	.LBB0_20-.LJTI0_8
	.long	.LBB0_78-.LJTI0_8
	.long	.LBB0_66-.LJTI0_8
	.long	.LBB0_70-.LJTI0_8
	.long	.LBB0_62-.LJTI0_8
	.long	.LBB0_90-.LJTI0_8
	.long	.LBB0_94-.LJTI0_8
.LJTI0_9:
	.long	.LBB0_16-.LJTI0_9
	.long	.LBB0_49-.LJTI0_9
	.long	.LBB0_37-.LJTI0_9
	.long	.LBB0_44-.LJTI0_9
	.long	.LBB0_33-.LJTI0_9
	.long	.LBB0_52-.LJTI0_9
	.long	.LBB0_57-.LJTI0_9
	.section	".gcc_except_table.layers_core$add_10_2","a",@progbits
	.p2align	2, 0x0
GCC_except_table0:
.Lexception0:
	.byte	255                             # @LPStart Encoding = omit
	.byte	255                             # @TType Encoding = omit
	.byte	1                               # Call site Encoding = uleb128
	.uleb128 .Lcst_end0-.Lcst_begin0
.Lcst_begin0:
	.uleb128 .Lfunc_begin0-.Lfunc_begin0    # >> Call Site 1 <<
	.uleb128 .Ltmp73-.Lfunc_begin0          #   Call between .Lfunc_begin0 and .Ltmp73
	.byte	0                               #     has no landing pad
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp73-.Lfunc_begin0          # >> Call Site 2 <<
	.uleb128 .Ltmp74-.Ltmp73                #   Call between .Ltmp73 and .Ltmp74
	.uleb128 .Ltmp75-.Lfunc_begin0          #     jumps to .Ltmp75
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp74-.Lfunc_begin0          # >> Call Site 3 <<
	.uleb128 .Ltmp17-.Ltmp74                #   Call between .Ltmp74 and .Ltmp17
	.byte	0                               #     has no landing pad
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp17-.Lfunc_begin0          # >> Call Site 4 <<
	.uleb128 .Ltmp18-.Ltmp17                #   Call between .Ltmp17 and .Ltmp18
	.uleb128 .Ltmp19-.Lfunc_begin0          #     jumps to .Ltmp19
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp18-.Lfunc_begin0          # >> Call Site 5 <<
	.uleb128 .Ltmp135-.Ltmp18               #   Call between .Ltmp18 and .Ltmp135
	.byte	0                               #     has no landing pad
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp135-.Lfunc_begin0         # >> Call Site 6 <<
	.uleb128 .Ltmp136-.Ltmp135              #   Call between .Ltmp135 and .Ltmp136
	.uleb128 .Ltmp137-.Lfunc_begin0         #     jumps to .Ltmp137
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp136-.Lfunc_begin0         # >> Call Site 7 <<
	.uleb128 .Ltmp132-.Ltmp136              #   Call between .Ltmp136 and .Ltmp132
	.byte	0                               #     has no landing pad
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp132-.Lfunc_begin0         # >> Call Site 8 <<
	.uleb128 .Ltmp133-.Ltmp132              #   Call between .Ltmp132 and .Ltmp133
	.uleb128 .Ltmp134-.Lfunc_begin0         #     jumps to .Ltmp134
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp133-.Lfunc_begin0         # >> Call Site 9 <<
	.uleb128 .Ltmp59-.Ltmp133               #   Call between .Ltmp133 and .Ltmp59
	.byte	0                               #     has no landing pad
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp59-.Lfunc_begin0          # >> Call Site 10 <<
	.uleb128 .Ltmp60-.Ltmp59                #   Call between .Ltmp59 and .Ltmp60
	.uleb128 .Ltmp61-.Lfunc_begin0          #     jumps to .Ltmp61
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp60-.Lfunc_begin0          # >> Call Site 11 <<
	.uleb128 .Ltmp3-.Ltmp60                 #   Call between .Ltmp60 and .Ltmp3
	.byte	0                               #     has no landing pad
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp3-.Lfunc_begin0           # >> Call Site 12 <<
	.uleb128 .Ltmp4-.Ltmp3                  #   Call between .Ltmp3 and .Ltmp4
	.uleb128 .Ltmp5-.Lfunc_begin0           #     jumps to .Ltmp5
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp4-.Lfunc_begin0           # >> Call Site 13 <<
	.uleb128 .Ltmp53-.Ltmp4                 #   Call between .Ltmp4 and .Ltmp53
	.byte	0                               #     has no landing pad
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp53-.Lfunc_begin0          # >> Call Site 14 <<
	.uleb128 .Ltmp54-.Ltmp53                #   Call between .Ltmp53 and .Ltmp54
	.uleb128 .Ltmp55-.Lfunc_begin0          #     jumps to .Ltmp55
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp54-.Lfunc_begin0          # >> Call Site 15 <<
	.uleb128 .Ltmp56-.Ltmp54                #   Call between .Ltmp54 and .Ltmp56
	.byte	0                               #     has no landing pad
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp56-.Lfunc_begin0          # >> Call Site 16 <<
	.uleb128 .Ltmp57-.Ltmp56                #   Call between .Ltmp56 and .Ltmp57
	.uleb128 .Ltmp58-.Lfunc_begin0          #     jumps to .Ltmp58
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp57-.Lfunc_begin0          # >> Call Site 17 <<
	.uleb128 .Ltmp96-.Ltmp57                #   Call between .Ltmp57 and .Ltmp96
	.byte	0                               #     has no landing pad
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp96-.Lfunc_begin0          # >> Call Site 18 <<
	.uleb128 .Ltmp97-.Ltmp96                #   Call between .Ltmp96 and .Ltmp97
	.uleb128 .Ltmp98-.Lfunc_begin0          #     jumps to .Ltmp98
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp97-.Lfunc_begin0          # >> Call Site 19 <<
	.uleb128 .Ltmp79-.Ltmp97                #   Call between .Ltmp97 and .Ltmp79
	.byte	0                               #     has no landing pad
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp79-.Lfunc_begin0          # >> Call Site 20 <<
	.uleb128 .Ltmp80-.Ltmp79                #   Call between .Ltmp79 and .Ltmp80
	.uleb128 .Ltmp81-.Lfunc_begin0          #     jumps to .Ltmp81
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp80-.Lfunc_begin0          # >> Call Site 21 <<
	.uleb128 .Ltmp93-.Ltmp80                #   Call between .Ltmp80 and .Ltmp93
	.byte	0                               #     has no landing pad
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp93-.Lfunc_begin0          # >> Call Site 22 <<
	.uleb128 .Ltmp94-.Ltmp93                #   Call between .Ltmp93 and .Ltmp94
	.uleb128 .Ltmp95-.Lfunc_begin0          #     jumps to .Ltmp95
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp94-.Lfunc_begin0          # >> Call Site 23 <<
	.uleb128 .Ltmp76-.Ltmp94                #   Call between .Ltmp94 and .Ltmp76
	.byte	0                               #     has no landing pad
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp76-.Lfunc_begin0          # >> Call Site 24 <<
	.uleb128 .Ltmp77-.Ltmp76                #   Call between .Ltmp76 and .Ltmp77
	.uleb128 .Ltmp78-.Lfunc_begin0          #     jumps to .Ltmp78
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp77-.Lfunc_begin0          # >> Call Site 25 <<
	.uleb128 .Ltmp0-.Ltmp77                 #   Call between .Ltmp77 and .Ltmp0
	.byte	0                               #     has no landing pad
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp0-.Lfunc_begin0           # >> Call Site 26 <<
	.uleb128 .Ltmp1-.Ltmp0                  #   Call between .Ltmp0 and .Ltmp1
	.uleb128 .Ltmp2-.Lfunc_begin0           #     jumps to .Ltmp2
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp1-.Lfunc_begin0           # >> Call Site 27 <<
	.uleb128 .Ltmp110-.Ltmp1                #   Call between .Ltmp1 and .Ltmp110
	.byte	0                               #     has no landing pad
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp110-.Lfunc_begin0         # >> Call Site 28 <<
	.uleb128 .Ltmp111-.Ltmp110              #   Call between .Ltmp110 and .Ltmp111
	.uleb128 .Ltmp112-.Lfunc_begin0         #     jumps to .Ltmp112
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp113-.Lfunc_begin0         # >> Call Site 29 <<
	.uleb128 .Ltmp114-.Ltmp113              #   Call between .Ltmp113 and .Ltmp114
	.uleb128 .Ltmp115-.Lfunc_begin0         #     jumps to .Ltmp115
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp116-.Lfunc_begin0         # >> Call Site 30 <<
	.uleb128 .Ltmp119-.Ltmp116              #   Call between .Ltmp116 and .Ltmp119
	.uleb128 .Ltmp120-.Lfunc_begin0         #     jumps to .Ltmp120
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp119-.Lfunc_begin0         # >> Call Site 31 <<
	.uleb128 .Ltmp138-.Ltmp119              #   Call between .Ltmp119 and .Ltmp138
	.byte	0                               #     has no landing pad
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp138-.Lfunc_begin0         # >> Call Site 32 <<
	.uleb128 .Ltmp139-.Ltmp138              #   Call between .Ltmp138 and .Ltmp139
	.uleb128 .Ltmp140-.Lfunc_begin0         #     jumps to .Ltmp140
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp141-.Lfunc_begin0         # >> Call Site 33 <<
	.uleb128 .Ltmp142-.Ltmp141              #   Call between .Ltmp141 and .Ltmp142
	.uleb128 .Ltmp143-.Lfunc_begin0         #     jumps to .Ltmp143
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp144-.Lfunc_begin0         # >> Call Site 34 <<
	.uleb128 .Ltmp147-.Ltmp144              #   Call between .Ltmp144 and .Ltmp147
	.uleb128 .Ltmp148-.Lfunc_begin0         #     jumps to .Ltmp148
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp147-.Lfunc_begin0         # >> Call Site 35 <<
	.uleb128 .Ltmp121-.Ltmp147              #   Call between .Ltmp147 and .Ltmp121
	.byte	0                               #     has no landing pad
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp121-.Lfunc_begin0         # >> Call Site 36 <<
	.uleb128 .Ltmp122-.Ltmp121              #   Call between .Ltmp121 and .Ltmp122
	.uleb128 .Ltmp123-.Lfunc_begin0         #     jumps to .Ltmp123
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp124-.Lfunc_begin0         # >> Call Site 37 <<
	.uleb128 .Ltmp125-.Ltmp124              #   Call between .Ltmp124 and .Ltmp125
	.uleb128 .Ltmp126-.Lfunc_begin0         #     jumps to .Ltmp126
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp127-.Lfunc_begin0         # >> Call Site 38 <<
	.uleb128 .Ltmp130-.Ltmp127              #   Call between .Ltmp127 and .Ltmp130
	.uleb128 .Ltmp131-.Lfunc_begin0         #     jumps to .Ltmp131
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp130-.Lfunc_begin0         # >> Call Site 39 <<
	.uleb128 .Ltmp31-.Ltmp130               #   Call between .Ltmp130 and .Ltmp31
	.byte	0                               #     has no landing pad
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp31-.Lfunc_begin0          # >> Call Site 40 <<
	.uleb128 .Ltmp32-.Ltmp31                #   Call between .Ltmp31 and .Ltmp32
	.uleb128 .Ltmp33-.Lfunc_begin0          #     jumps to .Ltmp33
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp34-.Lfunc_begin0          # >> Call Site 41 <<
	.uleb128 .Ltmp35-.Ltmp34                #   Call between .Ltmp34 and .Ltmp35
	.uleb128 .Ltmp36-.Lfunc_begin0          #     jumps to .Ltmp36
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp37-.Lfunc_begin0          # >> Call Site 42 <<
	.uleb128 .Ltmp40-.Ltmp37                #   Call between .Ltmp37 and .Ltmp40
	.uleb128 .Ltmp41-.Lfunc_begin0          #     jumps to .Ltmp41
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp40-.Lfunc_begin0          # >> Call Site 43 <<
	.uleb128 .Ltmp62-.Ltmp40                #   Call between .Ltmp40 and .Ltmp62
	.byte	0                               #     has no landing pad
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp62-.Lfunc_begin0          # >> Call Site 44 <<
	.uleb128 .Ltmp63-.Ltmp62                #   Call between .Ltmp62 and .Ltmp63
	.uleb128 .Ltmp64-.Lfunc_begin0          #     jumps to .Ltmp64
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp65-.Lfunc_begin0          # >> Call Site 45 <<
	.uleb128 .Ltmp66-.Ltmp65                #   Call between .Ltmp65 and .Ltmp66
	.uleb128 .Ltmp67-.Lfunc_begin0          #     jumps to .Ltmp67
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp68-.Lfunc_begin0          # >> Call Site 46 <<
	.uleb128 .Ltmp71-.Ltmp68                #   Call between .Ltmp68 and .Ltmp71
	.uleb128 .Ltmp72-.Lfunc_begin0          #     jumps to .Ltmp72
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp71-.Lfunc_begin0          # >> Call Site 47 <<
	.uleb128 .Ltmp42-.Ltmp71                #   Call between .Ltmp71 and .Ltmp42
	.byte	0                               #     has no landing pad
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp42-.Lfunc_begin0          # >> Call Site 48 <<
	.uleb128 .Ltmp43-.Ltmp42                #   Call between .Ltmp42 and .Ltmp43
	.uleb128 .Ltmp44-.Lfunc_begin0          #     jumps to .Ltmp44
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp45-.Lfunc_begin0          # >> Call Site 49 <<
	.uleb128 .Ltmp46-.Ltmp45                #   Call between .Ltmp45 and .Ltmp46
	.uleb128 .Ltmp47-.Lfunc_begin0          #     jumps to .Ltmp47
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp48-.Lfunc_begin0          # >> Call Site 50 <<
	.uleb128 .Ltmp51-.Ltmp48                #   Call between .Ltmp48 and .Ltmp51
	.uleb128 .Ltmp52-.Lfunc_begin0          #     jumps to .Ltmp52
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp51-.Lfunc_begin0          # >> Call Site 51 <<
	.uleb128 .Ltmp99-.Ltmp51                #   Call between .Ltmp51 and .Ltmp99
	.byte	0                               #     has no landing pad
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp99-.Lfunc_begin0          # >> Call Site 52 <<
	.uleb128 .Ltmp100-.Ltmp99               #   Call between .Ltmp99 and .Ltmp100
	.uleb128 .Ltmp101-.Lfunc_begin0         #     jumps to .Ltmp101
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp102-.Lfunc_begin0         # >> Call Site 53 <<
	.uleb128 .Ltmp103-.Ltmp102              #   Call between .Ltmp102 and .Ltmp103
	.uleb128 .Ltmp104-.Lfunc_begin0         #     jumps to .Ltmp104
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp105-.Lfunc_begin0         # >> Call Site 54 <<
	.uleb128 .Ltmp108-.Ltmp105              #   Call between .Ltmp105 and .Ltmp108
	.uleb128 .Ltmp109-.Lfunc_begin0         #     jumps to .Ltmp109
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp108-.Lfunc_begin0         # >> Call Site 55 <<
	.uleb128 .Ltmp82-.Ltmp108               #   Call between .Ltmp108 and .Ltmp82
	.byte	0                               #     has no landing pad
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp82-.Lfunc_begin0          # >> Call Site 56 <<
	.uleb128 .Ltmp83-.Ltmp82                #   Call between .Ltmp82 and .Ltmp83
	.uleb128 .Ltmp84-.Lfunc_begin0          #     jumps to .Ltmp84
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp85-.Lfunc_begin0          # >> Call Site 57 <<
	.uleb128 .Ltmp86-.Ltmp85                #   Call between .Ltmp85 and .Ltmp86
	.uleb128 .Ltmp87-.Lfunc_begin0          #     jumps to .Ltmp87
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp88-.Lfunc_begin0          # >> Call Site 58 <<
	.uleb128 .Ltmp91-.Ltmp88                #   Call between .Ltmp88 and .Ltmp91
	.uleb128 .Ltmp92-.Lfunc_begin0          #     jumps to .Ltmp92
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp91-.Lfunc_begin0          # >> Call Site 59 <<
	.uleb128 .Ltmp20-.Ltmp91                #   Call between .Ltmp91 and .Ltmp20
	.byte	0                               #     has no landing pad
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp20-.Lfunc_begin0          # >> Call Site 60 <<
	.uleb128 .Ltmp21-.Ltmp20                #   Call between .Ltmp20 and .Ltmp21
	.uleb128 .Ltmp22-.Lfunc_begin0          #     jumps to .Ltmp22
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp23-.Lfunc_begin0          # >> Call Site 61 <<
	.uleb128 .Ltmp24-.Ltmp23                #   Call between .Ltmp23 and .Ltmp24
	.uleb128 .Ltmp25-.Lfunc_begin0          #     jumps to .Ltmp25
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp26-.Lfunc_begin0          # >> Call Site 62 <<
	.uleb128 .Ltmp29-.Ltmp26                #   Call between .Ltmp26 and .Ltmp29
	.uleb128 .Ltmp30-.Lfunc_begin0          #     jumps to .Ltmp30
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp29-.Lfunc_begin0          # >> Call Site 63 <<
	.uleb128 .Ltmp6-.Ltmp29                 #   Call between .Ltmp29 and .Ltmp6
	.byte	0                               #     has no landing pad
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp6-.Lfunc_begin0           # >> Call Site 64 <<
	.uleb128 .Ltmp7-.Ltmp6                  #   Call between .Ltmp6 and .Ltmp7
	.uleb128 .Ltmp8-.Lfunc_begin0           #     jumps to .Ltmp8
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp9-.Lfunc_begin0           # >> Call Site 65 <<
	.uleb128 .Ltmp10-.Ltmp9                 #   Call between .Ltmp9 and .Ltmp10
	.uleb128 .Ltmp11-.Lfunc_begin0          #     jumps to .Ltmp11
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp12-.Lfunc_begin0          # >> Call Site 66 <<
	.uleb128 .Ltmp15-.Ltmp12                #   Call between .Ltmp12 and .Ltmp15
	.uleb128 .Ltmp16-.Lfunc_begin0          #     jumps to .Ltmp16
	.byte	0                               #   On action: cleanup
	.uleb128 .Ltmp15-.Lfunc_begin0          # >> Call Site 67 <<
	.uleb128 .Lfunc_end0-.Ltmp15            #   Call between .Ltmp15 and .Lfunc_end0
	.byte	0                               #     has no landing pad
	.byte	0                               #   On action: cleanup
.Lcst_end0:
	.p2align	2, 0x0
                                        # -- End function
