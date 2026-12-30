module Kt2_test

import Data.String
import Data.Vect

-- ============================================================================
-- Ülesanne 3 (IO)
-- Kirjuta Idrises protseduur `loendaLopuseni`, mis loeb ridahaaval kasutaja 
-- sisestatud täisarve (nt `cast` abil), kuni kasutaja sisestab rea "lopp".
-- Seejärel väljastab protseduur sisestatud arvude summa ja mitu arvu 
-- sisestati.
--
-- Näide:
-- Main> :exec loendaLopuseni
-- 4
-- 6
-- 10
-- lopp
-- Summa: 20
-- Kogus: 3
-- ============================================================================

-- Kirjuta oma lahendus siia.

mainIO : Nat -> Nat -> IO ()
mainIO x y = do
  sisend <- getLine
  if sisend == "" then do 
                  putStrLn (show x) 
                  putStrLn (show y)
    else mainIO (x + (cast sisend)) (y + 1)

loop : IO ()
loop = mainIO 0 0



-- ============================================================================
-- Ülesanne 4 (Vect ja pikkuse arvutamine)
-- Kirjuta funktsioon `kolmekordista`, mis kordab vektori iga elementi 
-- kolm korda. Määra ise sobiv tagastustüübi pikkus abifunktsiooniga.
--
-- Näited:
-- kolmekordista [1, 2] == [1, 1, 1, 2, 2, 2]
-- kolmekordista ["a"] == ["a", "a", "a"]
-- kolmekordista [] == []
-- ============================================================================

-- Kirjuta oma lahendus siia.
--

f : Nat -> Nat
f 0 = 0
f (S k) = S (S (S (f k)))

kolmx : {n : Nat} -> Vect n a  -> Vect (f n) a
kolmx [] = []
kolmx (y :: xs) = y :: y :: y :: (kolmx xs)


-- ============================================================================
-- Ülesanne 5 (Vect ja indeksid)
-- Kirjuta funktsioon `dropPrefix`, mis eemaldab vektorist esimesed `k` 
-- elementi ja tagastab ülejäänud vektori, ning funktsioon `setFirst`, mis 
-- asendab mittetühja vektori esimese elemendi uue väärtusega.
--
-- Näited:
-- dropPrefix 2 ['a', 'b', 'c', 'd'] == ['c', 'd']
-- setFirst 'Z' ['a', 'b', 'c'] == ['Z', 'b', 'c']
-- ============================================================================

-- Kirjuta oma lahendus siia.
dropPrefix : (k : Nat) -> Vect (k + n) a -> Vect n a
dropPrefix 0 [] = []
dropPrefix 0 (x :: xs) = x::xs
dropPrefix (S k) (x::xs) = dropPrefix k xs

setFirst : a -> Vect (S n) a -> Vect (S n) a
setFirst n (x::xs) = n :: xs

-- ============================================================================
-- Ülesanne 6 (Lineaarsed tüübid)
-- Kasuta allolevaid lineaarseid definitsioone:
-- ============================================================================

add' : (1 _ : Nat) -> (1 _ : Nat) -> Nat
add' x 0 = x
add' 0 (S k) = S k
add' (S j) (S k) = 2 + j + k

namespace Lin
    public export
    data List : Type -> Type where
        Nil  : Lin.List a
        (::) : (1 _ : a) -> (1 _ : Lin.List a) -> Lin.List a

-- a) Kirjuta lineaarne funktsioon `filterMapL` või `summaL`:
--    Kirjuta funktsioon `summaL`, mis liidab kokku lineaarse `Lin.List Nat`
--    kõik elemendid, tarbides iga elemendi täpselt ühe korra.
--
-- Näide:
-- Main> summaL [1, 2, 3, 4]
-- 10

-- Kirjuta oma lahendus siia.

-- b) Kirjuta funktsioon `kasutaVaidTeist`, mis võtab kaks lineaarset 
--    argumenti `x` ja `y` (tüübiga `a`), aga ühe neist (`x`) "kustutab" 
--    `0`-kontekstis ning tagastab `y` lineaarselt. (Mõtle läbi, millised 
--    kordsused peavad tüübis olema!)

-- Kirjuta oma lahendus siia.
--
summaL : (1 _ : Lin.List Nat) -> Nat
summaL [] = 0
summaL (x :: y) = add' x (summaL y)

kasutaVaidTeist : (0 _ : a) -> (1 _ : a) -> a
kasutaVaidTeist x y = y
