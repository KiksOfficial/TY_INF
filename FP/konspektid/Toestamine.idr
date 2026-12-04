module Toestamine

%default total

{-
============================================================
1. INTERAKTIIVNE TEOREEMITÕESTUS JA CURRY-HOWARDI VASTAVUS
============================================================
- Curry-Howardi vastavus ütleb: saame teha tõestusi prog. keelega

Loogikareegel:
              A   B
            ------- nimi
                C

Loogikareegel Idrises:
  nimi : a -> b
        --------
      ->   c

- Töötab, kuna Idrises on puhtad ja täielikud funktsioonid.
- Täielikuse jaoks võtmesõna total või kogu failile %default total
- Kontekstid (Γ) on impltsiitsed. (igal pool sama)
- Motivatsioon: saame tõestada midagi oma programmi kohta.

============================================================
2. KONJUNKTSIOON (conjI, conjE_L, conjE_R)
============================================================
       A   B
      ------- conjI
       A ∧ B

    A ∧ B                   A ∧ B
    ------- conjE_L         ------- conjE_R
      A                       B

============================================================
3. DISJUNKTSIOON (disjI_L, disjI_R, disjE)
============================================================
         A                         B
      ------- disjI_L           ------- disjI_R
       A ∨ B                     A ∨ B

    A ∨ B    A ⊃ C    B ⊃ C
    ----------------------- disjE
               C
============================================================
4. VÄÄRUS (REEGLEID POLE)
============================================================
-}

infixl 10 /\
data (/\) : Type -> Type -> Type where
  ConI : a -> b
        --------
      -> a /\ b

conEl : a /\ b
       --------
     ->   a
conEl (ConI x y) = x

conEr : a /\ b
       --------
     ->   b
conEr (ConI x y) = y

infixl 10 \/
data (\/) : Type -> Type -> Type where
  DisjIL :   a
          -------
       -> a \/ b

  DisjIR :   b
          -------
       -> a \/ b

disjE : a \/ b -> (a -> c) -> (b -> c)
       --------------------------------
     ->               c
disjE (DisjIL x) y z = y x
disjE (DisjIR x) y z = z x

-- data Void : Type where
  --konstruktoreid pole

falseE : (p: Type) -> Void
                      ----
                    -> p
falseE p v impossible

data (==) : a -> b -> Type where
  Refl: 
        ------
        a == a

plussNull : (n:Nat) -> n+0 = n
plussNull 0 = Refl
plussNull (S k) = 
    --S (plus k 0) = S k
    rewrite (plussNull k) in
      Refl

yl1 : a /\ b -> b /\ a
yl1 (ConI x y) = ConI y x

yl2 : (a -> b) /\ (a -> c) -> a -> (b /\ c)
yl2 (ConI x y) = \z => ConI (x z) (y z)

yl3 : a -> b -> b
yl3 x y = y

yl4 : a \/ b -> b /\ a
yl4 (DisjIL x) = ConI ?yl4_rhs_2 x
yl4 (DisjIR x) = ConI x ?yl4_rhs_5

not_ : Type -> Type
not_ t = t -> Void

yl4' : not_ a \/ b -> b /\ a
yl4' (DisjIL x) = ConI ?yl4'_rhs_2 ?yl4'_rhs_3
yl4' (DisjIR x) = ?yl4'_rhs_1

total
exfalso : Void -> p

yl6: (a \/ b) /\ c -> (a /\ c) \/ ( b /\ c)
yl6 (ConI x y) = DisjIL (ConI ?yl6_rhs_2 ?yl6_rhs_3)

yl7 : not_ (a \/ b) -> not_ a /\ not_ b
yl7 f = ConI (\x => f (DisjIL x)) (\x => f (DisjIR x))

total
plus0n : (n:Nat) -> 0+n = n
plus0n 0 = Refl
plus0n (S k) = Refl

total
plusn0 : (n:Nat) -> n+0 = n
plusn0 0 = Refl
plusn0 (S k) = rewrite plusn0 k in Refl


total
times1n : (n:Nat) -> 1 * n = n
times1n 0 = Refl
times1n (S k) = rewrite times1n k in Refl

rev : List a -> List a
rev [] = []
rev (x :: xs) = rev xs ++ [x]

revRev_rhs_1_rhs : (x : a) -> (xs : List a) -> rev (rev xs ++ [x]) = x :: xs
revRev_rhs_1_rhs x [] = Refl
revRev_rhs_1_rhs x (y :: xs) = ?revRev_rhs_1_rhs_rhs_1

revRev_rhs_1 : (x : a) -> (xs : List a) -> rev (rev xs ++ [x]) = x :: xs
revRev_rhs_1 x xs = revRev_rhs_1_rhs x xs

revRev : (xs: List a) -> rev ( rev xs) = xs
revRev [] = Refl
revRev (x :: xs) = revRev_rhs_1 x xs
