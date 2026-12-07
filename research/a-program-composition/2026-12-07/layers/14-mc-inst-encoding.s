.LBB0_4:                                # %bb8.i
	movl	(%rdi,%rcx,4), %edx             # encoding: [0x8b,0x14,0x8f]
                                        # <MCInst #2587 MOV32rm
                                        #  <MCOperand Reg:EDX>
                                        #  <MCOperand Reg:RDI>
                                        #  <MCOperand Imm:4>
                                        #  <MCOperand Reg:RCX>
                                        #  <MCOperand Imm:0>
                                        #  <MCOperand Reg:>>
	imull	%edx, %edx                      # encoding: [0x0f,0xaf,0xd2]
                                        # <MCInst #1837 IMUL32rr
                                        #  <MCOperand Reg:EDX>
                                        #  <MCOperand Reg:EDX>
                                        #  <MCOperand Reg:EDX>>
	addl	%edx, %eax                      # encoding: [0x01,0xd0]
                                        # <MCInst #643 ADD32rr
                                        #  <MCOperand Reg:EAX>
                                        #  <MCOperand Reg:EAX>
                                        #  <MCOperand Reg:EDX>>
	incq	%rcx                            # encoding: [0x48,0xff,0xc1]
                                        # <MCInst #1927 INC64r
                                        #  <MCOperand Reg:RCX>
                                        #  <MCOperand Reg:RCX>>
.LBB0_8:                                # %bb8.i
	cmpq	%rcx, %rsi                      # encoding: [0x48,0x39,0xce]
                                        # <MCInst #1335 CMP64rr
                                        #  <MCOperand Reg:RSI>
                                        #  <MCOperand Reg:RCX>>
	jne	.LBB0_4                         # encoding: [0x75,A]
                                        #   fixup A - offset: 1, value: .LBB0_4, kind: FK_PCRel_1
                                        # <MCInst #2000 JCC_1
                                        #  <MCOperand Expr:.LBB0_4>
                                        #  <MCOperand Imm:5>>
# %bb.9:                                # %_RINvXs2J_NtNtCseom6HVdvq1d_4core5slice4iterINtB7_4ItermENtNtNtNtBb_4iter6traits8iterator8Iterator4foldmNCINvNtNtBY_8adapters3map8map_foldRmmmNCNvCs3ffa20hPz6a_3sum14sum_of_squares0NCINvXsy_NtBW_5accummNtB31_3Sum3sumINtB1I_3MapBF_B2f_EE0E0EB2j_.exit
	retq                                    # encoding: [0xc3]
