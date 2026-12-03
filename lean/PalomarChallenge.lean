-- SPDX-License-Identifier: Apache-2.0
-- Copyright (c) 2026 Alexander Stephen Donahue
module

/-!
# Palomar Comparator Challenge Contract (`PalomarChallenge.lean`)

Self-contained zero-import statement-only challenge module for Palomar's isolated
canonical-challenge verifier (`lean -o PalomarChallenge.olean PalomarChallenge.lean`)
and `lake comparator --config comparator.json --paranoid`.

Contains ONLY the pure mathematical definitions from `WeylMagicFrontier.Cyclotomic`,
`Pillar1_SICRefutation`, `Pillar2_ManaLock`, `Pillar3_AlltopMagic`, `Pillar4_SingerCodes`,
and `Challenge` transitively referenced by the 15 target theorem statements, verbatim under
their exact original fully-qualified namespaces and names.

Every `sorry` below is intentional and matched against the completely sorry-free
`PalomarSolution.lean` across all 6 independent Lean 4.35.0 kernels.
This module is excluded from `defaultTargets` so `lake build` and `lake check --paranoid`
never ingest a single `sorry`.
-/

namespace WeylMagicFrontier

public section

/-- Gaussian integer `re + im * i`. -/
@[ext]
structure GaussInt where
  re : Int
  im : Int
  deriving DecidableEq, Repr, Inhabited

namespace GaussInt

@[expose] def zero : GaussInt := ⟨0, 0⟩
@[expose] def one : GaussInt := ⟨1, 0⟩
@[expose] def I : GaussInt := ⟨0, 1⟩
@[expose] def ofInt (n : Int) : GaussInt := ⟨n, 0⟩

@[expose] def add (x y : GaussInt) : GaussInt := ⟨x.re + y.re, x.im + y.im⟩
@[expose] def sub (x y : GaussInt) : GaussInt := ⟨x.re - y.re, x.im - y.im⟩
@[expose] def neg (x : GaussInt) : GaussInt := ⟨-x.re, -x.im⟩
@[expose] def mul (x y : GaussInt) : GaussInt :=
  ⟨x.re * y.re - x.im * y.im, x.re * y.im + x.im * y.re⟩
@[expose] def conj (x : GaussInt) : GaussInt := ⟨x.re, -x.im⟩
@[expose] def normSq (x : GaussInt) : Int := x.re * x.re + x.im * x.im
@[expose] def beq (x y : GaussInt) : Bool := (x.re == y.re) && (x.im == y.im)

instance : Add GaussInt := ⟨add⟩
instance : Sub GaussInt := ⟨sub⟩
instance : Neg GaussInt := ⟨neg⟩
instance : Mul GaussInt := ⟨mul⟩
instance : OfNat GaussInt 0 := ⟨zero⟩
instance : OfNat GaussInt 1 := ⟨one⟩

/-- Power of `i`: `i^(k mod 4)`. -/
@[expose] def powI (k : Nat) : GaussInt :=
  match k % 4 with
  | 0 => ⟨1, 0⟩
  | 1 => ⟨0, 1⟩
  | 2 => ⟨-1, 0⟩
  | _ => ⟨0, -1⟩

end GaussInt

/-- Exact ring `Z[i, omega_3] = Z[zeta_12]` in the integral basis `{1, i, omega, i*omega}`,
    where `i^2 = -1` and `omega^2 = -1 - omega`. -/
@[ext]
structure Zeta12 where
  a : Int  -- coeff of 1
  b : Int  -- coeff of i
  c : Int  -- coeff of omega
  d : Int  -- coeff of i * omega
  deriving DecidableEq, Repr, Inhabited

namespace Zeta12

@[expose] def zero : Zeta12 := ⟨0, 0, 0, 0⟩
@[expose] def one : Zeta12 := ⟨1, 0, 0, 0⟩
@[expose] def I : Zeta12 := ⟨0, 1, 0, 0⟩
@[expose] def omega : Zeta12 := ⟨0, 0, 1, 0⟩
@[expose] def ofInt (n : Int) : Zeta12 := ⟨n, 0, 0, 0⟩
@[expose] def ofGauss (z : GaussInt) : Zeta12 := ⟨z.re, z.im, 0, 0⟩

@[expose] def beq (x y : Zeta12) : Bool :=
  (x.a == y.a) && (x.b == y.b) && (x.c == y.c) && (x.d == y.d)

@[expose] def add (x y : Zeta12) : Zeta12 :=
  ⟨x.a + y.a, x.b + y.b, x.c + y.c, x.d + y.d⟩

@[expose] def sub (x y : Zeta12) : Zeta12 :=
  ⟨x.a - y.a, x.b - y.b, x.c - y.c, x.d - y.d⟩

@[expose] def neg (x : Zeta12) : Zeta12 :=
  ⟨-x.a, -x.b, -x.c, -x.d⟩

@[expose] def scaleInt (k : Int) (x : Zeta12) : Zeta12 :=
  ⟨k * x.a, k * x.b, k * x.c, k * x.d⟩

@[expose] def mul (x y : Zeta12) : Zeta12 :=
  let x0 : GaussInt := ⟨x.a, x.b⟩
  let x1 : GaussInt := ⟨x.c, x.d⟩
  let y0 : GaussInt := ⟨y.a, y.b⟩
  let y1 : GaussInt := ⟨y.c, y.d⟩
  let p00 := GaussInt.mul x0 y0
  let p11 := GaussInt.mul x1 y1
  let p01 := GaussInt.mul x0 y1
  let p10 := GaussInt.mul x1 y0
  let r0 := GaussInt.sub p00 p11
  let r1 := GaussInt.sub (GaussInt.add p01 p10) p11
  ⟨r0.re, r0.im, r1.re, r1.im⟩

@[expose] def conj (x : Zeta12) : Zeta12 :=
  ⟨x.a - x.c, -x.b + x.d, -x.c, x.d⟩

instance : Add Zeta12 := ⟨add⟩
instance : Sub Zeta12 := ⟨sub⟩
instance : Neg Zeta12 := ⟨neg⟩
instance : Mul Zeta12 := ⟨mul⟩
instance : OfNat Zeta12 0 := ⟨zero⟩
instance : OfNat Zeta12 1 := ⟨one⟩

@[expose] def powOmega (k : Nat) : Zeta12 :=
  match k % 3 with
  | 0 => ⟨1, 0, 0, 0⟩
  | 1 => ⟨0, 0, 1, 0⟩
  | _ => ⟨-1, 0, -1, 0⟩

@[expose] def normSqIntPart (x : Zeta12) : Int :=
  x.a * x.a - x.a * x.c + x.c * x.c + x.b * x.b - x.b * x.d + x.d * x.d

@[expose] def normSqSqrt3Part (x : Zeta12) : Int :=
  x.b * x.c - x.a * x.d

end Zeta12

/-- Exact cyclotomic ring `Z[zeta_5]` in integral basis `{1, z, z^2, z^3}` where
    `z^4 = -1 - z - z^2 - z^3` and `conj(z^k) = z^(5-k)`. -/
@[ext]
structure Zeta5 where
  c0 : Int
  c1 : Int
  c2 : Int
  c3 : Int
  deriving DecidableEq, Repr, Inhabited

namespace Zeta5

@[expose] def zero : Zeta5 := ⟨0, 0, 0, 0⟩
@[expose] def one : Zeta5 := ⟨1, 0, 0, 0⟩
@[expose] def ofInt (n : Int) : Zeta5 := ⟨n, 0, 0, 0⟩

@[expose] def beq (x y : Zeta5) : Bool :=
  (x.c0 == y.c0) && (x.c1 == y.c1) && (x.c2 == y.c2) && (x.c3 == y.c3)

@[expose] def add (x y : Zeta5) : Zeta5 :=
  ⟨x.c0 + y.c0, x.c1 + y.c1, x.c2 + y.c2, x.c3 + y.c3⟩

@[expose] def sub (x y : Zeta5) : Zeta5 :=
  ⟨x.c0 - y.c0, x.c1 - y.c1, x.c2 - y.c2, x.c3 - y.c3⟩

@[expose] def neg (x : Zeta5) : Zeta5 :=
  ⟨-x.c0, -x.c1, -x.c2, -x.c3⟩

@[expose] def scaleInt (k : Int) (x : Zeta5) : Zeta5 :=
  ⟨k * x.c0, k * x.c1, k * x.c2, k * x.c3⟩

@[expose] def powZeta (k : Nat) : Zeta5 :=
  match k % 5 with
  | 0 => ⟨1, 0, 0, 0⟩
  | 1 => ⟨0, 1, 0, 0⟩
  | 2 => ⟨0, 0, 1, 0⟩
  | 3 => ⟨0, 0, 0, 1⟩
  | _ => ⟨-1, -1, -1, -1⟩

@[expose] def mul (x y : Zeta5) : Zeta5 :=
  let p0 := x.c0 * y.c0
  let p1 := x.c0 * y.c1 + x.c1 * y.c0
  let p2 := x.c0 * y.c2 + x.c1 * y.c1 + x.c2 * y.c0
  let p3 := x.c0 * y.c3 + x.c1 * y.c2 + x.c2 * y.c1 + x.c3 * y.c0
  let p4 := x.c1 * y.c3 + x.c2 * y.c2 + x.c3 * y.c1
  let p5 := x.c2 * y.c3 + x.c3 * y.c2
  let p6 := x.c3 * y.c3
  ⟨p0 - p4 + p5, p1 - p4 + p6, p2 - p4, p3 - p4⟩

@[expose] def conj (x : Zeta5) : Zeta5 :=
  ⟨x.c0 - x.c1, -x.c1, x.c3 - x.c1, x.c2 - x.c1⟩

@[expose] def realTwiceInt (x : Zeta5) : Int := 2 * x.c0 - x.c2
@[expose] def realTwiceSqrt5 (x : Zeta5) : Int := -x.c2
@[expose] def sqrt5Elem : Zeta5 := ⟨-1, 0, -2, -2⟩
@[expose] def absSq (x : Zeta5) : Zeta5 := mul x (conj x)

@[expose] def zSqrt5LtZero (u v : Int) : Bool :=
  if u < 0 then
    if v ≤ 0 then true else 5 * v * v < u * u
  else
    if v < 0 then u * u < 5 * v * v else false

end Zeta5

/-- Finite integer summation over `Fin n`. -/
@[expose] def sumFin : {n : Nat} → (Fin n → Int) → Int
  | 0, _ => 0
  | _ + 1, f => f ⟨0, Nat.zero_lt_succ _⟩ + sumFin (fun i => f i.succ)

end

end WeylMagicFrontier

namespace WeylMagicFrontier.Pillar1

public section

/-- A 3-component vector over `Z[i, omega_3]`. -/
@[ext]
structure Vec3 where
  v0 : Zeta12
  v1 : Zeta12
  v2 : Zeta12
  deriving DecidableEq, Repr, Inhabited

namespace Vec3

@[expose] def beq (u v : Vec3) : Bool :=
  Zeta12.beq u.v0 v.v0 && Zeta12.beq u.v1 v.v1 && Zeta12.beq u.v2 v.v2

@[expose] def e0 : Vec3 := ⟨Zeta12.one, Zeta12.zero, Zeta12.zero⟩
@[expose] def e1 : Vec3 := ⟨Zeta12.zero, Zeta12.one, Zeta12.zero⟩
@[expose] def e2 : Vec3 := ⟨Zeta12.zero, Zeta12.zero, Zeta12.one⟩

@[expose] def scale (s : Zeta12) (v : Vec3) : Vec3 :=
  ⟨Zeta12.mul s v.v0, Zeta12.mul s v.v1, Zeta12.mul s v.v2⟩

@[expose] def add (u v : Vec3) : Vec3 :=
  ⟨Zeta12.add u.v0 v.v0, Zeta12.add u.v1 v.v1, Zeta12.add u.v2 v.v2⟩

@[expose] def inner (u v : Vec3) : Zeta12 :=
  Zeta12.add
    (Zeta12.add (Zeta12.mul (Zeta12.conj u.v0) v.v0)
                (Zeta12.mul (Zeta12.conj u.v1) v.v1))
    (Zeta12.mul (Zeta12.conj u.v2) v.v2)

/-- Exact collinearity predicate via vanishing `2 x 2` minors over `Z[i, omega_3]`. -/
@[expose] def isCollinear (u w : Vec3) : Bool :=
  Zeta12.beq (Zeta12.mul u.v0 w.v1) (Zeta12.mul u.v1 w.v0) &&
  Zeta12.beq (Zeta12.mul u.v0 w.v2) (Zeta12.mul u.v2 w.v0) &&
  Zeta12.beq (Zeta12.mul u.v1 w.v2) (Zeta12.mul u.v2 w.v1)

/-- Action of Weyl-Heisenberg displacement `X^p Z^q` on `Vec3`. -/
@[expose] def actWH (p q : Nat) (v : Vec3) : Vec3 :=
  let get (k : Nat) : Zeta12 :=
    if k % 3 == 0 then v.v0 else if k % 3 == 1 then v.v1 else v.v2
  let coord (y : Nat) : Zeta12 :=
    let x := (y + 3 - p % 3) % 3
    Zeta12.mul (Zeta12.powOmega (q * x)) (get x)
  ⟨coord 0, coord 1, coord 2⟩

@[expose] def rationalFiducial (a b c : Int) : Vec3 :=
  ⟨Zeta12.zero, Zeta12.ofInt c, ⟨-a, -b, 0, 0⟩⟩

@[expose] def v345 : Vec3 := rationalFiducial 3 4 5

end Vec3

/-- Exact `2 x 2` matrix over `F_3` encoded as natural numbers in `{0, 1, 2}` for
    instantaneous kernel reduction! -/
@[ext]
structure SL2F3 where
  a : Nat
  b : Nat
  c : Nat
  d : Nat
  deriving DecidableEq, Repr, Inhabited

/-- Exact list of all 24 elements of `SL(2, F_3)`. -/
@[expose] def allSL2F3 : List SL2F3 :=
  ([0, 1, 2] : List Nat).flatMap fun a =>
  ([0, 1, 2] : List Nat).flatMap fun b =>
  ([0, 1, 2] : List Nat).flatMap fun c =>
  ([0, 1, 2] : List Nat).filterMap fun d =>
    if (a * d + 2 * (b * c)) % 3 == 1 then some ⟨a, b, c, d⟩ else none

/-- Exact projective Clifford element `(p, q, F)` in `PCliff_3 = Z_3^2 x SL(2, F_3)`. -/
@[ext]
structure PCliff3 where
  p : Nat
  q : Nat
  F : SL2F3
  deriving DecidableEq, Repr, Inhabited

/-- Exact enumeration of all 216 elements of `PCliff_3`. -/
@[expose] def allPCliff3 : List PCliff3 :=
  ([0, 1, 2] : List Nat).flatMap fun p =>
  ([0, 1, 2] : List Nat).flatMap fun q =>
  allSL2F3.map fun F => ⟨p, q, F⟩

/-- Exact scaled metaplectic matrix entry `M_F[y, x] in Z[omega_3]`. -/
@[expose] def metaEntry (F : SL2F3) (y x : Nat) : Zeta12 :=
  if F.b == 0 then
    if y == (F.a * x) % 3 then
      Zeta12.powOmega (2 * F.c * F.a * x * x)
    else
      Zeta12.zero
  else
    Zeta12.powOmega (2 * F.b * (F.d * y * y + x * y + F.a * x * x))

@[expose] def metaScale (F : SL2F3) : Int :=
  if F.b == 0 then 1 else 3

@[expose] def actMeta (F : SL2F3) (v : Vec3) : Vec3 :=
  let row (y : Nat) : Zeta12 :=
    Zeta12.add
      (Zeta12.add (Zeta12.mul (metaEntry F y 0) v.v0)
                  (Zeta12.mul (metaEntry F y 1) v.v1))
      (Zeta12.mul (metaEntry F y 2) v.v2)
  ⟨row 0, row 1, row 2⟩

@[expose] def actPCliff3 (g : PCliff3) (v : Vec3) : Vec3 :=
  Vec3.actWH g.p g.q (actMeta g.F v)

@[expose] def checkMetaUnitary (F : SL2F3) : Bool :=
  ([0, 1, 2] : List Nat).all fun x1 =>
  ([0, 1, 2] : List Nat).all fun x2 =>
    let entry :=
      Zeta12.add
        (Zeta12.add
          (Zeta12.mul (Zeta12.conj (metaEntry F 0 x1)) (metaEntry F 0 x2))
          (Zeta12.mul (Zeta12.conj (metaEntry F 1 x1)) (metaEntry F 1 x2)))
        (Zeta12.mul (Zeta12.conj (metaEntry F 2 x1)) (metaEntry F 2 x2))
    let expected := if x1 == x2 then Zeta12.ofInt (metaScale F) else Zeta12.zero
    Zeta12.beq entry expected

@[expose] def checkMetaSymplecticCov (F : SL2F3) : Bool :=
  let checkGen (p0 q0 p1 q1 : Nat) : Bool :=
    ([0, 1, 2] : List Nat).any fun phaseExp =>
      let ph := Zeta12.powOmega phaseExp
      let basis : List Vec3 := [Vec3.e0, Vec3.e1, Vec3.e2]
      basis.all fun e =>
        Vec3.beq (actMeta F (Vec3.actWH p0 q0 e)) (Vec3.scale ph (Vec3.actWH p1 q1 (actMeta F e)))
  checkGen 1 0 F.a F.c && checkGen 0 1 F.b F.d

@[expose] def stabilizerOf (v : Vec3) : List PCliff3 :=
  allPCliff3.filter fun g => Vec3.isCollinear v (actPCliff3 g v)

@[expose] def diagPhaseGroup : List PCliff3 :=
  [ ⟨0, 0, ⟨1, 0, 0, 1⟩⟩
  , ⟨0, 0, ⟨1, 0, 1, 1⟩⟩
  , ⟨0, 0, ⟨1, 0, 2, 1⟩⟩
  ]

end

end WeylMagicFrontier.Pillar1

namespace WeylMagicFrontier.Pillar2

public section

@[expose] def signWitnessTraceSq (D : Nat) (s : Fin (D * D) → Int) : Int :=
  sumFin (fun u : Fin (D * D) =>
    sumFin (fun v : Fin (D * D) =>
      s u * s v * (if u = v then (D : Int) else 0)))

@[expose] def cubicOriginMult (p r : Nat) : Nat :=
  ((List.range p).filter (fun x => ((p - 2) * x * x * x) % p == r)).length

@[expose] def isConstantOriginMult (p : Nat) : Bool :=
  (List.range p).all (fun r => cubicOriginMult p r == 1)

end

end WeylMagicFrontier.Pillar2

namespace WeylMagicFrontier.Pillar3

public section

structure AlltopFieldModel (q : Nat) where
  add : Fin q → Fin q → Fin q
  neg : Fin q → Fin q
  mul : Fin q → Fin q → Fin q
  zero : Fin q
  one : Fin q
  add_comm : ∀ x y, add x y = add y x
  add_assoc : ∀ x y z, add (add x y) z = add x (add y z)
  add_zero : ∀ x, add x zero = x
  add_neg : ∀ x, add x (neg x) = zero
  mul_comm : ∀ x y, mul x y = mul y x
  mul_assoc : ∀ x y z, mul (mul x y) z = mul x (mul y z)
  mul_one : ∀ x, mul x one = x
  left_distrib : ∀ x y z, mul x (add y z) = add (mul x y) (mul x z)
  mul_zero_eq : ∀ x, mul x zero = zero
  no_zero_div : ∀ x y, mul x y = zero → x = zero ∨ y = zero
  six_ne_zero : add (add (add one one) one) (add (add one one) one) ≠ zero

namespace AlltopFieldModel

@[expose] def two {q : Nat} (M : AlltopFieldModel q) : Fin q := M.add M.one M.one
@[expose] def three {q : Nat} (M : AlltopFieldModel q) : Fin q := M.add (M.two) M.one
@[expose] def six {q : Nat} (M : AlltopFieldModel q) : Fin q := M.add M.three M.three
@[expose] def sq {q : Nat} (M : AlltopFieldModel q) (x : Fin q) : Fin q := M.mul x x
@[expose] def cube {q : Nat} (M : AlltopFieldModel q) (x : Fin q) : Fin q := M.mul (M.mul x x) x

end AlltopFieldModel

@[expose] def alltopAmbiguitySq (q : Nat) (a b : Fin q) : Int :=
  if a.val = 0 then
    if b.val = 0 then (q : Int) * (q : Int) else 0
  else
    (q : Int)

/-- Exact bit-parity of `n` (for 3-qubit Pauli `Z^b` phase `(-1)^popcount(x & b)`). -/
@[expose] def bitParity3 (n : Nat) : Int :=
  let b0 := n % 2
  let b1 := (n / 2) % 2
  let b2 := (n / 4) % 2
  if (b0 + b1 + b2) % 2 == 0 then 1 else -1

@[expose] def vHoggarAt : Nat → GaussInt
  | 0 => ⟨1, 1⟩
  | 2 => ⟨-1, 0⟩
  | 3 => ⟨1, 0⟩
  | 4 => ⟨0, -1⟩
  | 5 => ⟨-1, 0⟩
  | _ => ⟨0, 0⟩

/-- Tail-recursive integer summation over `0..n-1` for ultra-low kernel stack depth. -/
@[expose] def sumNatInt (n : Nat) (f : Nat → Int) : Int :=
  Nat.rec (fun acc => acc) (fun j ih acc => ih (acc + f j)) n 0

@[expose] def sumNatGauss (n : Nat) (f : Nat → GaussInt) : GaussInt :=
  Nat.rec (fun acc => acc) (fun j ih acc => ih (GaussInt.add acc (f j))) n GaussInt.zero

@[expose] def hoggarFourthMoment : Int :=
  sumNatInt 8 fun a =>
    sumNatInt 8 fun b =>
      let ov := sumNatGauss 8 fun x =>
        let sign := bitParity3 (Nat.land x b)
        let term := GaussInt.mul (GaussInt.conj (vHoggarAt x)) (vHoggarAt (Nat.xor x a))
        if sign == 1 then term else GaussInt.neg term
      let n2 := ov.normSq
      n2 * n2

@[expose] def hoggarNormSq : Int :=
  sumNatInt 8 fun x => (vHoggarAt x).normSq

@[expose] def v44At : Nat → GaussInt
  | 0 => ⟨8, 0⟩
  | 1 => ⟨-1, 2⟩
  | 2 => ⟨0, -4⟩
  | 3 => ⟨7, 0⟩
  | 4 => ⟨0, -1⟩
  | 5 => ⟨5, -4⟩
  | 6 => ⟨-1, 1⟩
  | 7 => ⟨-5, 5⟩
  | 8 => ⟨6, 0⟩
  | 9 => ⟨7, 1⟩
  | 10 => ⟨0, -2⟩
  | 11 => ⟨1, 3⟩
  | 12 => ⟨0, 1⟩
  | 13 => ⟨1, 2⟩
  | 14 => ⟨1, 1⟩
  | 15 => ⟨-3, -3⟩
  | _ => ⟨0, 0⟩

@[expose] def v44NormSq : Int :=
  sumNatInt 16 fun x => (v44At x).normSq

@[expose] def v44Overlap (p1 p2 q1 q2 : Nat) : GaussInt :=
  sumNatGauss 4 fun x1 =>
    sumNatGauss 4 fun x2 =>
      let idx1 := 4 * x1 + x2
      let idx2 := 4 * ((x1 + p1) % 4) + ((x2 + p2) % 4)
      let ph := GaussInt.powI (q1 * x1 + q2 * x2)
      GaussInt.mul (GaussInt.conj (v44At idx1)) (GaussInt.mul ph (v44At idx2))

@[expose] def v44FourthMoment : Int :=
  sumNatInt 4 fun p1 =>
    sumNatInt 4 fun p2 =>
      sumNatInt 4 fun q1 =>
        sumNatInt 4 fun q2 =>
          let n2 := (v44Overlap p1 p2 q1 q2).normSq
          n2 * n2

@[expose] def phi5AmpAt : Nat → Int
  | 0 => 12
  | 1 => 9
  | 2 => 10
  | 3 => 10
  | 4 => 9
  | _ => 0

@[expose] def phi5VecAt (x : Nat) : Zeta5 :=
  Zeta5.scaleInt (phi5AmpAt x) (Zeta5.powZeta ((x * x * x) % 5))

@[expose] def phi5NormSq : Int :=
  (List.range 5).foldl (fun acc x => acc + phi5AmpAt x * phi5AmpAt x) 0

@[expose] def phi5FourthMoment : Zeta5 :=
  (List.range 5).foldl (fun accP p =>
    (List.range 5).foldl (fun accQ q =>
      let ov := (List.range 5).foldl (fun accX x =>
        let ph := Zeta5.powZeta (q * x)
        let term := Zeta5.mul (Zeta5.conj (phi5VecAt x)) (Zeta5.mul ph (phi5VecAt ((x + p) % 5)))
        Zeta5.add accX term) Zeta5.zero
      let n2 := Zeta5.absSq ov
      let n4 := Zeta5.mul n2 n2
      Zeta5.add accQ n4) accP) Zeta5.zero

end

end WeylMagicFrontier.Pillar3

namespace WeylMagicFrontier.Pillar4

public section

@[expose] def circEntry {n : Nat} (f : Fin n → Int) (i j : Fin n) : Int :=
  f ⟨(j.val + n - i.val) % n, Nat.mod_lt _ (Fin.pos i)⟩

@[expose] def vecMulCirc {n : Nat} (v f : Fin n → Int) (k : Fin n) : Int :=
  sumFin (fun j : Fin n => v j * circEntry f j k)

@[expose] def circMulVec {n : Nat} (f v : Fin n → Int) (i : Fin n) : Int :=
  sumFin (fun j : Fin n => circEntry f i j * v j)

@[expose] def circConv {n : Nat} (g f : Fin n → Int) (k : Fin n) : Int :=
  sumFin (fun j : Fin n => g j * f ⟨(k.val + n - j.val) % n, Nat.mod_lt _ (Fin.pos k)⟩)

@[expose] def gf2Mul (a b modPoly deg : Nat) : Nat :=
  let rec go (fuel a b acc : Nat) : Nat :=
    match fuel with
    | 0 => acc
    | f + 1 =>
      let acc' := if b % 2 == 1 then Nat.xor acc a else acc
      let a1 := a * 2
      let a' := if a1 >= (1 <<< deg) then Nat.xor a1 modPoly else a1
      go f a' (b / 2) acc'
  go deg a b 0

@[expose] def gf2Trace (x modPoly deg : Nat) : Nat :=
  let rec go (fuel cur acc : Nat) : Nat :=
    match fuel with
    | 0 => acc
    | f + 1 => go f (gf2Mul cur cur modPoly deg) (Nat.xor acc cur)
  go deg x 0

@[expose] def buildGf2Pows (n modPoly deg : Nat) : List Nat :=
  let rec go (steps cur : Nat) (acc : List Nat) : List Nat :=
    match steps with
    | 0 => acc.reverse
    | s + 1 => go s (gf2Mul cur 2 modPoly deg) (cur :: acc)
  go n 1 []

@[expose] def listGetBool (l : List Bool) (i : Nat) : Bool :=
  match l, i with
  | [], _ => false
  | x :: _, 0 => x
  | _ :: xs, k + 1 => listGetBool xs k

/-- Tail-recursive `all` over `0..n-1` avoiding `List.range` stack depth. -/
@[expose] def allNat (n : Nat) (p : Nat → Bool) : Bool :=
  let rec go (k : Nat) : Bool :=
    match k with
    | 0 => true
    | j + 1 => if p j then go j else false
  go n

@[expose] def checkConj24Instance (deg modPoly : Nat) : Bool × Bool :=
  let n := (1 <<< deg) - 1
  let pows := buildGf2Pows n modPoly deg
  let tauE : List Bool := pows.map (fun el => gf2Trace el modPoly deg == 0)
  let supQe : List Nat := (List.range n).filter (fun j => listGetBool tauE ((3 * j) % n))
  let allUMinusOdd := allNat n fun k =>
    let cnt := supQe.foldl (fun acc j =>
      if listGetBool tauE ((k + n - j) % n) then acc + 1 else acc) 0
    cnt % 2 == 1
  let allUPlusOdd := allNat n fun k =>
    let cnt := supQe.foldl (fun acc j =>
      if listGetBool tauE ((k + j) % n) then acc + 1 else acc) 0
    cnt % 2 == 1
  (allUMinusOdd, allUPlusOdd)

@[expose] def gfP3Mul (p c0 c1 c2 : Nat) (u v : Nat × Nat × Nat) : Nat × Nat × Nat :=
  let (u0, u1, u2) := u
  let (v0, v1, v2) := v
  let r0 := (u0 * v0) % p
  let r1 := (u0 * v1 + u1 * v0) % p
  let r2 := (u0 * v2 + u1 * v1 + u2 * v0) % p
  let r3 := (u1 * v2 + u2 * v1) % p
  let r4 := (u2 * v2) % p
  let r3' := (r3 + p * p - (r4 * c2) % p) % p
  let r2' := (r2 + p * p - (r4 * c1) % p) % p
  let r1' := (r1 + p * p - (r4 * c0) % p) % p
  let f2 := (r2' + p * p - (r3' * c2) % p) % p
  let f1 := (r1' + p * p - (r3' * c1) % p) % p
  let f0 := (r0 + p * p - (r3' * c0) % p) % p
  (f0, f1, f2)

@[expose] def gfP3Pow (p c0 c1 c2 : Nat) (base : Nat × Nat × Nat) (exp : Nat) : Nat × Nat × Nat :=
  let rec go (fuel e : Nat) (bv av : Nat × Nat × Nat) : Nat × Nat × Nat :=
    match fuel with
    | 0 => av
    | f + 1 =>
      let av' := if e % 2 == 1 then gfP3Mul p c0 c1 c2 av bv else av
      let bv' := gfP3Mul p c0 c1 c2 bv bv
      go f (e / 2) bv' av'
  go 12 exp base (1, 0, 0)

@[expose] def gfP3Trace (p c0 c1 c2 : Nat) (el : Nat × Nat × Nat) : Nat :=
  let t1 := el
  let t2 := gfP3Pow p c0 c1 c2 el p
  let t3 := gfP3Pow p c0 c1 c2 el (p * p)
  (t1.1 + t2.1 + t3.1) % p

/-- Structural tail-recursive bitmask & support builder for `tauH` over `GF(p^3)` (reduces in `decide`!). -/
@[expose] def buildTauHMaskAndSup (p c0 c1 c2 n : Nat) : Nat × List Nat :=
  let rec go (steps idx : Nat) (cur : Nat × Nat × Nat) (mask : Nat) (sup : List Nat) : Nat × List Nat :=
    match steps with
    | 0 => (mask, sup.reverse)
    | s + 1 =>
      let isZero := gfP3Trace p c0 c1 c2 cur == 0
      let mask' := if isZero then mask + (1 <<< idx) else mask
      let sup' := if isZero then idx :: sup else sup
      go s (idx + 1) (gfP3Mul p c0 c1 c2 cur (0, 1, 0)) mask' sup'
  go n 0 (1, 0, 0) 0 []

@[expose] def bitAt (mask idx : Nat) : Nat := (mask >>> idx) % 2

/-- Structural tail-recursive verifier of ALL T4b hypotheses & explicit weight-(p+1) logical
    witness `L_line = (tauH | tauH)` on `Q(p, 2)` using O(1) bitmask lookups! -/
@[expose] def verifyQp2LineWitness (p c0 c1 c2 : Nat) : Bool :=
  let n := p * p + p + 1
  let (maskH, supH) := buildTauHMaskAndSup p c0 c1 c2 n
  let rec buildQ (steps idx maskQ : Nat) (supQ : List Nat) : Nat × List Nat :=
    match steps with
    | 0 => (maskQ, supQ.reverse)
    | s + 1 =>
      if bitAt maskH ((2 * idx) % n) == 1 then
        buildQ s (idx + 1) (maskQ + (1 <<< idx)) (idx :: supQ)
      else
        buildQ s (idx + 1) maskQ supQ
  let (maskQ, supQ) := buildQ n 0 0 []
  let wtOk := (supH.length == p + 1) && (supQ.length == p + 1)
  let lineOk := allNat n fun i =>
    let s := supH.foldl (fun acc j => acc + bitAt maskH ((j + n - i) % n)) 0
    s % p == 1
  let commOk := allNat n fun i =>
    let s := supH.foldl (fun acc j =>
      acc + supQ.foldl (fun acc2 q =>
        acc2 + bitAt maskH ((j + 2 * n - i - q) % n)) 0) 0
    s % p == 1
  let rec checkC (steps k : Nat) (allMinusLtP hasMinusGe2 allPlusLe2 hasPlus2 : Bool)
      (sumMinus sumPlus : Nat) : Bool :=
    match steps with
    | 0 =>
      allMinusLtP && hasMinusGe2 && (sumMinus == p * (p + 1)) &&
      allPlusLe2 && hasPlus2 && (sumPlus == p * (p + 1))
    | s + 1 =>
      let cm := supH.foldl (fun acc h => acc + bitAt maskQ ((k + n - h) % n)) 0
      let cp := supH.foldl (fun acc h => acc + bitAt maskQ ((k + h) % n)) 0
      checkC s (k + 1)
        (allMinusLtP && (cm < p))
        (hasMinusGe2 || (cm >= 2))
        (allPlusLe2 && (cp <= 2))
        (hasPlus2 || (cp == 2))
        (sumMinus + cm * (cm - 1))
        (sumPlus + cp * (cp - 1))
  wtOk && lineOk && commOk && checkC n 0 true false true false 0 0

end

end WeylMagicFrontier.Pillar4

namespace WeylMagicFrontier.Challenge

public section

open WeylMagicFrontier.Pillar1
open WeylMagicFrontier.Pillar2
open WeylMagicFrontier.Pillar3
open WeylMagicFrontier.Pillar4

abbrev T1aStmt : Prop :=
  ∀ a b c : Int, a * a + b * b = c * c →
    ∀ p q : Fin 3, (p.val ≠ 0 ∨ q.val ≠ 0) →
      let ov := Vec3.inner (Vec3.rationalFiducial a b c) (Vec3.actWH p.val q.val (Vec3.rationalFiducial a b c))
      4 * Zeta12.normSqIntPart ov = (2 * (c * c)) * (2 * (c * c)) ∧
      Zeta12.normSqSqrt3Part ov = 0

abbrev T1bStmt : Prop :=
  allSL2F3.length = 24 ∧
  allSL2F3.Nodup ∧
  allPCliff3.length = 216 ∧
  allPCliff3.Nodup ∧
  (∀ p q a b c d : Fin 3,
    (a.val * d.val + 2 * (b.val * c.val)) % 3 = 1 ↔
      ⟨p.val, q.val, ⟨a.val, b.val, c.val, d.val⟩⟩ ∈ allPCliff3) ∧
  allSL2F3.all checkMetaUnitary = true ∧
  allSL2F3.all checkMetaSymplecticCov = true ∧
  (∀ (s : Zeta12) (u : Vec3), Vec3.isCollinear u (Vec3.scale s u) = true) ∧
  (∀ p q : Fin 3, (p.val ≠ 0 ∨ q.val ≠ 0) →
    let ov := Vec3.inner Vec3.v345 (Vec3.actWH p.val q.val Vec3.v345)
    4 * Zeta12.normSqIntPart ov = 2500 ∧ Zeta12.normSqSqrt3Part ov = 0) ∧
  stabilizerOf Vec3.v345 = diagPhaseGroup ∧
  (∀ g ∈ stabilizerOf Vec3.v345,
    actPCliff3 g Vec3.v345 = Vec3.scale (Zeta12.powOmega (2 * g.F.c)) Vec3.v345 ∧
    actPCliff3 g Vec3.e1 = Vec3.scale (Zeta12.powOmega (2 * g.F.c)) Vec3.e1 ∧
    actPCliff3 g Vec3.e2 = Vec3.scale (Zeta12.powOmega (2 * g.F.c)) Vec3.e2) ∧
  (∀ c1 c2 : Zeta12,
    Vec3.add (Vec3.scale c1 Vec3.e1) (Vec3.scale c2 Vec3.e2) = ⟨Zeta12.zero, Zeta12.zero, Zeta12.zero⟩ →
    c1 = Zeta12.zero ∧ c2 = Zeta12.zero)

abbrev T1cStmt : Prop :=
  (∀ m0 m1 m2 : Int,
    let d := m0 + m1 + m2
    (3 * m0 - d) * (3 * m0 - d) + (3 * m1 - d) * (3 * m1 - d) + (3 * m2 - d) * (3 * m2 - d) =
    3 * ((m0 - m1) * (m0 - m1) + (m0 - m2) * (m0 - m2) + (m1 - m2) * (m1 - m2))) ∧
  (∀ d m : Int,
    ((d ≥ 7 ∧ (3 * m - d) * (3 * m - d) ≤ 12) → m ≥ 2) ∧
    ((d ≥ 4 ∧ 3 * m ≥ d) → m ≥ 2))

abbrev T1dStmt : Prop :=
  ∀ m0 m1 m2 : Int,
    m0 + m1 + m2 = 4 → 2 * m0 - m1 - m2 = 2 → m1 = m2 →
    m0 = 2 ∧ m1 = 1 ∧ m2 = 1 ∧ m0 ≥ 2

abbrev T2aStmt : Prop :=
  ∀ (D : Nat) (s : Fin (D * D) → Int),
    (∀ u, s u * s u = 1) →
    signWitnessTraceSq D s = (D : Int) * (D : Int) * (D : Int)

abbrev T2bStmt : Prop :=
  ∀ {D : Nat} (N : Int) (e : Fin D → Int) (k : Fin D),
    sumFin (fun j : Fin D => e j * e j) ≤ (D : Int) * (N * N) →
    (D : Int) * (N * N) < 2 * (e k * e k) →
    0 < e k →
    (∀ j : Fin D, j ≠ k →
      e j * e j ≤ (D : Int) * (N * N) - e k * e k ∧
      e j * e j < e k * e k ∧ -e k < e j ∧ e j < e k) ∧
    (∀ (c : Fin D → Int) (j0 : Fin D), j0 ≠ k → c j0 ≠ 0 →
      sumFin (fun j : Fin D => (c j * c j) * e j) <
        e k * sumFin (fun j : Fin D => c j * c j))

abbrev T2cStmt : Prop :=
  (∀ (p : Nat), p ≥ 5 → p % 3 = 2 → (∀ x : Nat, x % p ≠ 0 → x ^ (p - 1) % p = 1) →
    let e := (2 * p - 1) / 3
    3 * e = 2 * (p - 1) + 1 ∧
    ∀ x : Nat, ((x ^ 3) ^ e) % p = x % p ∧ ((x ^ e) ^ 3) % p = x % p) ∧
  (∀ (p g : Nat), g ^ 3 % p = 1 → ∀ x : Nat, (g * x) ^ 3 % p = x ^ 3 % p) ∧
  (isConstantOriginMult 5 = true ∧ isConstantOriginMult 11 = true ∧
   isConstantOriginMult 17 = true ∧ isConstantOriginMult 23 = true ∧
   isConstantOriginMult 7 = false ∧ isConstantOriginMult 13 = false ∧
   isConstantOriginMult 19 = false ∧
   cubicOriginMult 7 0 = 1 ∧ cubicOriginMult 7 2 = 3 ∧ cubicOriginMult 7 1 = 0)

abbrev T3aStmt : Prop :=
  (∀ (q : Nat), q ≥ 1 →
    sumFin (fun a : Fin q => sumFin (fun b : Fin q =>
      alltopAmbiguitySq q a b * alltopAmbiguitySq q a b)) =
    (q : Int) * (q : Int) * (q : Int) * (2 * (q : Int) - 1)) ∧
  (∀ {q : Nat} (M : AlltopFieldModel q) (a h : Fin q),
    a ≠ M.zero → M.mul (M.mul M.six a) h = M.zero → h = M.zero)

abbrev T3bStmt : Prop :=
  ∀ {q : Nat} {R : Type} (M : AlltopFieldModel q)
    (mulR : R → R → R) (oneR : R)
    (_ : ∀ u v w, mulR (mulR u v) w = mulR u (mulR v w))
    (_ : ∀ u v, mulR u v = mulR v u)
    (_ : ∀ u, mulR oneR u = u)
    (chi : Fin q → R)
    (_ : chi M.zero = oneR)
    (_ : ∀ u v, chi (M.add u v) = mulR (chi u) (chi v)),
    let psiAlltop : Fin q → R := fun x => chi (M.cube x)
    let actCa : Fin q → (Fin q → R) → (Fin q → R) :=
      fun a phi x =>
        mulR (chi (M.neg (M.add (M.mul (M.mul M.three a) (M.sq x))
                                (M.mul (M.mul M.three (M.sq a)) x))))
             (phi (M.add x a))
    (∀ a x : Fin q, actCa a psiAlltop x = mulR (chi (M.cube a)) (psiAlltop x)) ∧
    (∀ phi : Fin q → R,
      (∀ a x : Fin q, actCa a phi x = mulR (chi (M.cube a)) (phi x)) →
      ∀ a : Fin q, phi a = mulR (psiAlltop a) (phi M.zero))

abbrev T3cStmt : Prop :=
  (∀ (D : Nat) (hD : D ≥ 2) (N : Int) (p : Fin (D * D) → Int),
    p ⟨0, Nat.mul_pos (Nat.lt_of_lt_of_le (Nat.zero_lt_succ 1) hD) (Nat.lt_of_lt_of_le (Nat.zero_lt_succ 1) hD)⟩ = N →
    sumFin p = (D : Int) * N →
    ((D : Int) + 1) * sumFin (fun k : Fin (D * D) => p k * p k) ≥ 2 * (D : Int) * (N * N) ∧
    (2 * (D : Int) - 1) * ((D : Int) + 1) - 2 * ((D : Int) * (D : Int)) = (D : Int) - 1 ∧
    0 < (D : Int) - 1) ∧
  (hoggarNormSq = 6 ∧ hoggarFourthMoment = 2304 ∧
   9 * hoggarFourthMoment = 2 * 8 * (hoggarNormSq ^ 4) ∧
   64 * hoggarFourthMoment < 15 * 8 * (hoggarNormSq ^ 4)) ∧
  (v44NormSq = 354 ∧ 256 * v44FourthMoment < 31 * 16 * (v44NormSq ^ 4))

abbrev T3dStmt : Prop :=
  Zeta5.mul Zeta5.sqrt5Elem Zeta5.sqrt5Elem = Zeta5.ofInt 5 ∧
  (∀ x : Zeta5, x.c1 = 0 → x.c2 = x.c3 →
    Zeta5.scaleInt 2 x =
      Zeta5.add (Zeta5.ofInt (Zeta5.realTwiceInt x))
                (Zeta5.scaleInt (Zeta5.realTwiceSqrt5 x) Zeta5.sqrt5Elem)) ∧
  phi5NormSq = 506 ∧
  Zeta5.beq (Zeta5.conj phi5FourthMoment) phi5FourthMoment = true ∧
  phi5FourthMoment.c1 = 0 ∧
  phi5FourthMoment.c2 = phi5FourthMoment.c3 ∧
  let diff := Zeta5.sub (Zeta5.scaleInt 25 phi5FourthMoment)
                        (Zeta5.ofInt (9 * 5 * (phi5NormSq ^ 4)))
  Zeta5.zSqrt5LtZero (Zeta5.realTwiceInt diff) (Zeta5.realTwiceSqrt5 diff) = true

abbrev T4aStmt : Prop :=
  (∀ m r : Nat, m ≥ 3 → r < m →
    ¬ ((2 ^ m - 1) ∣ 1) ∧ ¬ ((2 ^ m - 1) ∣ 3) ∧ ¬ ((2 ^ m - 1) ∣ (3 * 2 ^ r - 1))) ∧
  (((2 ^ 3 - 1) ∣ (3 * 2 ^ 1 + 1)) ∧
    ∀ m r : Nat, m ≥ 4 → r < m → ¬ ((2 ^ m - 1) ∣ (3 * 2 ^ r + 1))) ∧
  (∀ m i e : Nat, m ≥ 1 → (((2 ^ m - 1) ∣ (2 ^ i * e)) ↔ ((2 ^ m - 1) ∣ e))) ∧
  (∀ {n : Nat}, n ≥ 7 →
    ∀ (A : Fin n → Fin n → Bool),
      (∀ c : Fin n, ∃ r : Fin n, A r c = true) →
      (∀ c : Fin n, ∃ r : Fin n, A r c = false) →
      (∀ (u : Fin n → Bool),
        let rowComb (j : Fin n) : Bool :=
          (List.finRange n).foldl (fun acc r => xor acc (u r && A r j)) false
        (∃ j : Fin n, rowComb j = true) →
        3 ≤ ((List.finRange n).filter (fun j => rowComb j)).length) →
      (∀ c : Fin n,
        (∃ _r : Fin n, true = true) ∧
        (∃ r : Fin n, A r c = true) ∧
        (∃ r : Fin n, xor true (A r c) = true)) ∧
      (∀ j0 j1 : Fin n, j0 ≠ j1 →
        let xVec (j : Fin n) : Bool := (j == j0) || (j == j1)
        (((List.finRange n).filter (fun j => xVec j)).length = 2) ∧
        (∀ u : Fin n → Bool,
          let rowComb (j : Fin n) : Bool :=
            (List.finRange n).foldl (fun acc r => xor acc (u r && A r j)) false
          ¬ (∀ j : Fin n, rowComb j = xVec j))))

abbrev T4bStmt : Prop :=
  ∀ {n : Nat} (p : Nat), p ≥ 3 →
    ∀ (tauH tauQ : Fin n → Int),
      (∀ k : Fin n, tauH k = 0 ∨ tauH k = 1) →
      sumFin tauQ = (p : Int) + 1 →
      (∀ i : Fin n, circMulVec tauH tauH i % (p : Int) = 1) →
      (∀ k : Fin n, 0 ≤ vecMulCirc tauH tauQ k ∧ vecMulCirc tauH tauQ k < (p : Int)) →
      sumFin (fun k : Fin n => vecMulCirc tauH tauQ k * (vecMulCirc tauH tauQ k - 1)) =
        (p : Int) * ((p : Int) + 1) →
      (∀ i : Fin n, (circMulVec (circConv tauQ tauH) tauH i - circMulVec tauH tauH i) % (p : Int) = 0) ∧
      (¬ ∃ u : Fin n → Int,
        (∀ k : Fin n, vecMulCirc u tauH k % (p : Int) = tauH k % (p : Int)) ∧
        (∀ k : Fin n, vecMulCirc u (circConv tauQ tauH) k % (p : Int) = tauH k % (p : Int)))

abbrev T4cStmt : Prop :=
  (checkConj24Instance 3 11 = (true, false) ∧
   checkConj24Instance 4 19 = (true, true) ∧
   checkConj24Instance 5 37 = (true, true) ∧
   checkConj24Instance 6 67 = (true, true)) ∧
  (verifyQp2LineWitness 3 1 0 2 = true ∧
   verifyQp2LineWitness 5 2 0 1 = true ∧
   verifyQp2LineWitness 7 2 1 1 = true ∧
   verifyQp2LineWitness 11 3 0 1 = true)

abbrev AllFrontierTheoremsStmt : Prop :=
  T1aStmt ∧ T1bStmt ∧ T1cStmt ∧ T1dStmt ∧
  T2aStmt ∧ T2bStmt ∧ T2cStmt ∧
  T3aStmt ∧ T3bStmt ∧ T3cStmt ∧ T3dStmt ∧
  T4aStmt ∧ T4bStmt ∧ T4cStmt

end

end WeylMagicFrontier.Challenge

namespace WeylMagicFrontier.Palomar

open Challenge

public theorem prove_t1a : T1aStmt := by sorry
public theorem prove_t1b : T1bStmt := by sorry
public theorem prove_t1c : T1cStmt := by sorry
public theorem prove_t1d : T1dStmt := by sorry
public theorem prove_t2a : T2aStmt := by sorry
public theorem prove_t2b : T2bStmt := by sorry
public theorem prove_t2c : T2cStmt := by sorry
public theorem prove_t3a : T3aStmt := by sorry
public theorem prove_t3b : T3bStmt := by sorry
public theorem prove_t3c : T3cStmt := by sorry
public theorem prove_t3d : T3dStmt := by sorry
public theorem prove_t4a : T4aStmt := by sorry
public theorem prove_t4b : T4bStmt := by sorry
public theorem prove_t4c : T4cStmt := by sorry
public theorem prove_all_frontier_theorems : AllFrontierTheoremsStmt := by sorry

end WeylMagicFrontier.Palomar
