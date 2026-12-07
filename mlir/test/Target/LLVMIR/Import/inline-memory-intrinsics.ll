; RUN: mlir-translate -import-llvm %s | FileCheck %s --check-prefix=IMPORT
; RUN: mlir-translate -import-llvm %s | mlir-translate -mlir-to-llvmir | opt -passes=verify -S | FileCheck %s --check-prefix=LLVM

; Inline memory intrinsics accept runtime lengths. Preserve the length's type
; and the inline and volatile guarantees through the LLVM dialect.

; IMPORT-LABEL: llvm.func @memcpy_inline_dynamic
; IMPORT-SAME: %[[DST:[[:alnum:]]+]]: !llvm.ptr, %[[SRC:[[:alnum:]]+]]: !llvm.ptr, %[[LEN:[[:alnum:]]+]]: i32
; IMPORT: "llvm.intr.memcpy.inline"(%[[DST]], %[[SRC]], %[[LEN]]) <{isVolatile = false}> : (!llvm.ptr, !llvm.ptr, i32) -> ()
; LLVM-LABEL: define void @memcpy_inline_dynamic(
; LLVM-SAME: ptr %[[DST:[[:alnum:]]+]], ptr %[[SRC:[[:alnum:]]+]], i32 %[[LEN:[[:alnum:]]+]])
; LLVM: call void @llvm.memcpy.inline.p0.p0.i32(ptr %[[DST]], ptr %[[SRC]], i32 %[[LEN]], i1 false)
define void @memcpy_inline_dynamic(ptr %dst, ptr %src, i32 %len) {
  call void @llvm.memcpy.inline.p0.p0.i32(ptr %dst, ptr %src, i32 %len, i1 false)
  ret void
}

; IMPORT-LABEL: llvm.func @memcpy_inline_dynamic_volatile
; IMPORT-SAME: %[[DST:[[:alnum:]]+]]: !llvm.ptr<1>, %[[SRC:[[:alnum:]]+]]: !llvm.ptr, %[[LEN:[[:alnum:]]+]]: i64
; IMPORT: "llvm.intr.memcpy.inline"(%[[DST]], %[[SRC]], %[[LEN]]) <{isVolatile = true}> : (!llvm.ptr<1>, !llvm.ptr, i64) -> ()
; LLVM-LABEL: define void @memcpy_inline_dynamic_volatile(
; LLVM-SAME: ptr addrspace(1) %[[DST:[[:alnum:]]+]], ptr %[[SRC:[[:alnum:]]+]], i64 %[[LEN:[[:alnum:]]+]])
; LLVM: call void @llvm.memcpy.inline.p1.p0.i64(ptr addrspace(1) %[[DST]], ptr %[[SRC]], i64 %[[LEN]], i1 true)
define void @memcpy_inline_dynamic_volatile(ptr addrspace(1) %dst, ptr %src, i64 %len) {
  call void @llvm.memcpy.inline.p1.p0.i64(ptr addrspace(1) %dst, ptr %src, i64 %len, i1 true)
  ret void
}

; IMPORT-LABEL: llvm.func @memset_inline_dynamic
; IMPORT-SAME: %[[DST:[[:alnum:]]+]]: !llvm.ptr, %[[VAL:[[:alnum:]]+]]: i8, %[[LEN:[[:alnum:]]+]]: i64
; IMPORT: "llvm.intr.memset.inline"(%[[DST]], %[[VAL]], %[[LEN]]) <{isVolatile = false}> : (!llvm.ptr, i8, i64) -> ()
; LLVM-LABEL: define void @memset_inline_dynamic(
; LLVM-SAME: ptr %[[DST:[[:alnum:]]+]], i8 %[[VAL:[[:alnum:]]+]], i64 %[[LEN:[[:alnum:]]+]])
; LLVM: call void @llvm.memset.inline.p0.i64(ptr %[[DST]], i8 %[[VAL]], i64 %[[LEN]], i1 false)
define void @memset_inline_dynamic(ptr %dst, i8 %val, i64 %len) {
  call void @llvm.memset.inline.p0.i64(ptr %dst, i8 %val, i64 %len, i1 false)
  ret void
}

; IMPORT-LABEL: llvm.func @memset_inline_dynamic_volatile
; IMPORT-SAME: %[[DST:[[:alnum:]]+]]: !llvm.ptr<1>, %[[VAL:[[:alnum:]]+]]: i8, %[[LEN:[[:alnum:]]+]]: i32
; IMPORT: "llvm.intr.memset.inline"(%[[DST]], %[[VAL]], %[[LEN]]) <{isVolatile = true}> : (!llvm.ptr<1>, i8, i32) -> ()
; LLVM-LABEL: define void @memset_inline_dynamic_volatile(
; LLVM-SAME: ptr addrspace(1) %[[DST:[[:alnum:]]+]], i8 %[[VAL:[[:alnum:]]+]], i32 %[[LEN:[[:alnum:]]+]])
; LLVM: call void @llvm.memset.inline.p1.i32(ptr addrspace(1) %[[DST]], i8 %[[VAL]], i32 %[[LEN]], i1 true)
define void @memset_inline_dynamic_volatile(ptr addrspace(1) %dst, i8 %val, i32 %len) {
  call void @llvm.memset.inline.p1.i32(ptr addrspace(1) %dst, i8 %val, i32 %len, i1 true)
  ret void
}

declare void @llvm.memcpy.inline.p0.p0.i32(ptr, ptr, i32, i1 immarg)
declare void @llvm.memcpy.inline.p1.p0.i64(ptr addrspace(1), ptr, i64, i1 immarg)
declare void @llvm.memset.inline.p0.i64(ptr, i8, i64, i1 immarg)
declare void @llvm.memset.inline.p1.i32(ptr addrspace(1), i8, i32, i1 immarg)
