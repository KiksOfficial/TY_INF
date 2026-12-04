module K11
-- ainult täielikud funktsioonid tagavad turvalisuse
%default total 
 
infixl 10 /\
data (/\) : Type -> Type -> Type where
    ConI : a -> b
           ------
        -> a /\ b
 
-- Väljaviimise reegleid ise defineerima ei pea aga saame nende paikapidavust kontrollida.
conEl : a /\ b
        ------
     ->   a
conEl (ConI x y) = x
 
 
conEr : a /\ b
        ------
     ->   b
conEr (ConI x y) = y


infixl 11 \/
data (\/) : Type -> Type -> Type where
    DisjIl :   a
             ------
          -> a \/ b
 
    DisjIr :   b
             ------
          -> a \/ b
 
disjE : (a\/b)  ->  (a -> c)  ->  (b -> c) 
        ----------------------------------
    ->               c
disjE (DisjIl x) f g = f x
disjE (DisjIr x) f g = g x

%hide Not  -- juba std. teegis olemas
 
data Not : Type -> Type where
    NotI :   (a -> Void)
             -----------
          ->    Not a
 
NotE : Not a -> a
       ----------
    ->    Void
NotE (NotI f) y = f y
 
--data Void : Type where
---- meelega jäetud tühjaks
 
 
VoidE : Void
        ----
    ->    b
VoidE q impossible


ex1 :  a /\ (b -> c) /\ (a -> b)  ->  c
ex1 (ConI (ConI x z) y) = z (y x)

--(Vihje: kasuta lambdat)
ex2 : a \/ Not a -> (a -> b) \/ (b -> a)
ex2 (DisjIl x) = DisjIr (\y => x)
ex2 (DisjIr (NotI f)) = DisjIl (\a => VoidE (f a ))

data Even : Nat -> Type where
    Even_Zero : --------
                 Even 0
 
    Even_Succ :    Even n
                ------------
              -> Even (2+n)
 
even4 : Even 4
even4 = Even_Succ (Even_Succ Even_Zero)
 
even8 : Even 8
even8 = Even_Succ (Even_Succ (Even_Succ (Even_Succ Even_Zero)))
 
plusEvenEven :  Even n -> Even m
               ------------------
             ->    Even (n+m)
plusEvenEven Even_Zero y = y
plusEvenEven (Even_Succ x) y = Even_Succ (plusEvenEven x y)
 
 
multEvenEven :  Even n -> Even m
               ------------------
             ->    Even (n*m)
multEvenEven Even_Zero Even_Zero = Even_Zero
multEvenEven Even_Zero (Even_Succ x) = Even_Zero
multEvenEven (Even_Succ x) y = (plusEvenEven y (plusEvenEven y (multEvenEven x y)))
{-
 0 m : Nat
   x : Even n
   y : Even m
 0 n : Nat
------------------------------
multEvenEven_rhs_1 : Even (plus m (plus m (mult n m)))-}

data Odd : Nat -> Type where
    Odd_one : --------
               Odd 1
 
    Odd_Succ :    Odd n
                -----------
              -> Odd (2+n)
 
odd7 : Odd 7
odd7 = Odd_Succ (Odd_Succ (Odd_Succ Odd_one))
 
evenOdd :   Even n
          ----------
        -> Odd (1+n)
evenOdd Even_Zero = Odd_one
evenOdd (Even_Succ x) = Odd_Succ (evenOdd x)
 
 
plusOddOdd :  Odd n  ->  Odd m
             -------------------
           ->     Even (n+m)
plusOddOdd Odd_one Odd_one = Even_Succ Even_Zero
plusOddOdd Odd_one (Odd_Succ x) = Even_Succ (plusOddOdd (Odd_one) x)
plusOddOdd (Odd_Succ x) b = Even_Succ (plusOddOdd x b)
{-
 0 m : Nat
   x : Odd n
   b : Odd m
 0 n : Nat
------------------------------
plusOddOdd_v_1 : Even (S (S (plus n m)))
  -}
 
plusEvenOdd :  Even n  ->  Odd m
             -------------------
           ->     Odd (n+m)
plusEvenOdd Even_Zero Odd_one = Odd_one
plusEvenOdd Even_Zero (Odd_Succ x) = Odd_Succ x
plusEvenOdd (Even_Succ x) b = Odd_Succ (plusEvenOdd x b)

{- 
0 m : Nat
   x : Even n
   b : Odd m
 0 n : Nat
------------------------------
plusEvenOdd_v_1 : Odd (S (S (plus n m)))

-}
 
plusNullOdd :    Odd m
              ------------
            -> Odd (m+0)
plusNullOdd Odd_one = Odd_one
plusNullOdd (Odd_Succ x) = Odd_Succ (plusNullOdd x)

data (===) : Type -> Type -> Type where
    Refl : {a:Type}
          ----------
        -> a === a

myrewrite : (p:a -> Type) -> {x:a} -> {y:a} -> x===y -> p y -> p x
myrewrite p Refl h = h

plusAssoc : (m:Nat) -> (n:Nat) -> (q:Nat)
            ------------------------------
          ->  m + (n + q) = (m + n) + q
plusAssoc Z Z Z = Refl
plusAssoc Z Z (S k) = Refl
plusAssoc Z (S k) q = Refl
plusAssoc (S k) n q = 
  let mingi_var = (plusAssoc k n q) in 
      rewrite mingi_var in
      Refl

{-
   k : Nat
   q : Nat
   n : Nat
------------------------------
plusAssoc_v_1 : S (plus k (plus n q)) = S (plus (plus k n) q)
-}
