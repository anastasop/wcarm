@@% as -w -g -o #.o % && ld -o # #.o 
@@

	.equ bufsiz, 1048576 
	.equ toksiz, 1048576 
	.equ nonletter, 0 
	.equ pmmap, 64
	.equ smmap, 1048576

	.data
errmsg:	.asciz "!error\n"
buf:	.space bufsiz, 0
bufp:	.word 0x00000000, 0x00000000
token:	.space toksiz, 0
tokenp:	.word 0x00000000, 0x00000000
fmtp:	.space toksiz, 0
memp:	.word 0x00000000, 0x00000000
root:	.word 0x00000000
stkp:	.word 0x00000000

	.global _start
	.text
_start:
	bl newtoken
loop:	bl getc
	cmp r0, #-1
	beq flush
	bl lowerc 
	mov r1, #0
	cmp r0, #nonletter 
	addne r1, r1, #1
	ldr r6, =tokenp
	ldm r6, {r7, r8}
	cmp r7, r8
	addlt r1, r1, #2
	cmp r1, #1
	beq append 
	cmp r1, #2
	beq emit
	cmp r1, #3
	beq append
	b loop
append:	bl putc 
	b loop
emit:	bl update 
	bl newtoken
	b loop

lowerc:
	mov r1, #0
	cmp r0, #97
	addge r1, r1, #1
	cmp r0, #122
	addle r1, r1, #1
	cmp r1, #2
	bxeq lr
	mov r1, #0
	cmp r0, #65
	addge r1, r1, #1
	cmp r0, #90
	addle r1, r1, #1
	cmp r1, #2
	movne r0, #nonletter
	addeq r0, r0, #32
	bx lr 

flush:	ldr r6, =tokenp
	ldm r6, {r7, r8}
	cmp r7, r8
	blne update 
	b report 

report:
	bl inord
	bl println
	bl exit

newtoken:
	ldr r7, =token
	ldr r8, =tokenp
	str r7, [r8], #4 
	str r7, [r8] 
	bx lr

println:
	ldr r6, =tokenp
	ldm r6, {r7, r8}
	mov r0, #1
	mov r1, r7
	sub r2, r8, r7 
	sub r2, r2, #1
	mov r7, #4
	svc 0
	cmp r0, #-1
	beq fatal
	cmp r0, r2 
	bne fatal
	bx lr

exit:
	mov r0, #0
	mov r7, #1
	svc 0

fatal:
	mov r0, #2 
	ldr r1, =errmsg
	mov r2, #7 
	mov r7, #4
	svc 0
	mov r0, #2
	mov r7, #1
	svc 0	

putc:
	ldr r6, =tokenp
	ldr r7, [r6, #4]
	strb r0, [r7], #1
	str r7, [r6, #4] 
	bx lr

getc:
	ldr r6, =bufp
	ldm r6, {r7, r8}
	cmp r7, r8 
	bne takec 
fillc:	push {lr}
	bl read
	pop {lr}
	cmp r0, #0
	moveq r0, #-1
	bxeq lr
takec:	ldr r6, =bufp
	ldr r7, [r6] 
	ldrb r0, [r7], #1
	str r7, [r6]
	bx lr

read:
	mov r0, #0
	ldr r1, =buf
	ldr r2, =bufsiz
	mov r7, #3
	svc 0
	cmp r0, #-1
	beq fatal 
	ldr r6, =bufp
	ldr r7, =buf
	add r8, r7, r0
	stm r6, {r7, r8}
	bx lr

update:
	push {lr}
	ldr r1, =root
traver:	ldr r2, [r1]
	cmp r2, #0
	beq add 
	ldr r6, =tokenp
	ldm r6, {r7, r8}
	sub r5, r8, r7
	ldrh r4, [r2, #10]
	add r3, r2, #12
strcmp:	orr r10, r4, r5 @ idiot used mul r10, r4, r5
	cmp r10, #0
	beq found
	cmp r4, #0
	beq right 
	cmp r5, #0
	beq left
	sub r4, r4, #1
	sub r5, r5, #1
	ldrb r10, [r3], #1
	ldrb r11, [r7], #1
	cmp r11, r10
	beq strcmp
	bls left 
	bhs right
left:	mov r1, r2	
	b traver
right:	add r1, r2, #4 
	b traver
add:	push {r1}
	bl allocn
	pop {r1}
	str r0, [r1]
	mov r2, #1
	strh r2, [r0, #8]
	pop {lr}
	bx lr
found:	ldrh r3, [r2, #8]
	add r3, r3, #1
	strh r3, [r2, #8]
	pop {lr}
	bx lr

allocn:
	ldr r6, =tokenp
	ldm r6, {r7, r8}
	sub r0, r8, r7
	add r0, #12
	push {r7, r8, lr}
	bl malloc
	pop {r7, r8, lr}
	mov r9, r0
	mov r10, #0
	str r10, [r9]
	str r10, [r9, #4]
	strh r10, [r9, #8]
	sub r1, r8, r7
	strh r1, [r9, #10]
	add r9, r9, #12
strcpy:	ldrb r2, [r7], #1
	strb r2, [r9], #1
	subs r1, r1, #1
	bne strcpy
	bx lr

malloc:
	add r0, r0, #3
	mvn r1, #3 
	and r0, r0, r1 
	ldr r6, =memp
	ldm r6, {r7, r8}
	sub r1, r8, r7
	cmp r0, r1 
	bls alloc
mmap:	push {r0}
	mov r0, #0
	ldr r1, =pmmap 
	mov r2, #3
	mov r3, #34
	mov r4, #-1
	mov r5, #0
	mov r7, #192
	svc #0
	cmp r0, #0
	beq fatal 
	mov r7, r0 
	ldr r8, =smmap
	add r8, r0, r8
	pop {r1}
alloc:	mov r0, r7 
	add r7, r7, r1
	ldr r6, =memp
	stm r6, {r7, r8}
	bx lr

prints:	
	push {lr}
	ldrh r1, [r0]
	add r2, r0, #2
psl:	cmp r1, #0 
	beq pse
	ldrb r0, [r2], #1
	bl putc
	sub r1, r1, #1
	b psl
pse:	pop {lr}
	bx lr

printi:
	push {lr}
	ldr r4, =fmtp
	mov r5, r4 
	mov r3, #10
pil:	udiv r1, r0, r3
	mls r2, r1, r3, r0
	add r2, #48
	strb r2, [r5], #1
	cmp r1, #0
	movne r0, r1
	bne pil 
pip:	ldrb r0, [r5, #-1]!
	bl putc
	cmp r4, r5
	ble pip 
	pop {lr}
	bx lr

inord:	
	push {lr}
	ldr r0, =stkp
	str sp, [r0]
	ldr r7, =root
	ldr r7, [r7] 
	mov r8, #0
	push {r7}
	push {r8}
inordt:	ldr r1, =stkp
	ldr r1, [r1]
	cmp r1, sp
	popeq {lr}
	bxeq lr

	ldr r8, [sp]
	ldr r7, [sp, #4]
	cmp r8, #0
	beq lstep
	cmp r8, #1
	beq rstep
	cmp r8, #2
	beq estep

lstep:	ldr r7, [sp, #4] 
	ldr r7, [r7]
	mov r8, #1
	str r8, [sp]
	cmp r7, #0
	mov r0, #0
	pushne {r7}
	pushne {r0} 
	b inordt

rstep:	ldr r7, [sp, #4]
	mov r0, r7
	bl printn

	ldr r7, [sp, #4] 
	ldr r7, [r7, #4]
	mov r8, #2
	str r8, [sp]
	cmp r7, #0
	mov r0, #0
	pushne {r7}
	pushne {r0}
	b inordt

estep:	pop {r7, r8}
	b inordt

printn:
	push {lr}
	push {r0}
	ldrh r0, [r0, #8]
	bl printi
	mov r0, #0x20 
	bl putc
	pop {r0}
	add r0, r0, #10
	bl prints
	mov r0, #0x0a
	bl putc
	pop {lr}
	bx lr
