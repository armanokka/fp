# Лабораторная работа 2.
Вариант: sc-set


ФИО: Торениязов Арман Ажинияз Улы 

Цель: освоиться с построением пользовательских типов данных, полиморфизмом, рекурсивными алгоритмами и средствами тестирования (unit testing, property-based testing).

## Структура
Множество (`Set`) реализовано как враппер над собственной хеш-таблицей `Table`, где важен только факт присутствия ключа, а не количество вхождений. Поэтому в таблице хранятся пары вида `k -> ()`:
```
newtype Set a = Set (SCH.Table a ())
    deriving (Show)
```
## Реализация
### Основные операции Set
### Вставка элементов
```
insert :: (Eq a, Hashable a) => a -> Set a -> Set a
insert x (Set table) = Set (SCH.insert x () table)
```

### Удаление элементов
```
delete :: (Eq a, Hashable a) => a -> Set a -> Set a
delete x (Set table) = Set (SCH.delete x table)
```

### Объединение
```
union :: (Eq a, Hashable a) => Set a -> Set a -> Set a
union (Set t1) (Set t2) =
    Set (SCH.unionWith (\_ _ -> ()) t1 t2)
```

### Разность и пересечение
```
difference :: (Eq a, Hashable a) => Set a -> Set a -> Set a
difference (Set t1) (Set t2) =
    Set $ foldr removeIfInT2 t1 (SCH.toList t2)
  where
    removeIfInT2 (k, _) acc = SCH.delete k acc
intersection :: (Eq a, Hashable a) => Set a -> Set a -> Set a
intersection (Set t1) (Set t2) =
    Set $ foldr addIfCommon SCH.empty (SCH.toList t1)
  where
    addIfCommon (k, _) acc =
        if SCH.member k t2
           then SCH.insert k () acc
           else acc
```

### Размер множества
```
size :: Set a -> Int
size (Set table) = length (SCH.toList table)
```

### Фильтрация
```
filterSet :: (Eq a, Hashable a) => (a -> Bool) -> Set a -> Set a
filterSet p = fromList . filter p . toList
```

### Отображение
```
mapSet :: (Eq b, Hashable b) => (a -> b) -> Set a -> Set b
mapSet f = fromList . map f . toList
```

### Свёртки
```
foldrSet :: (a -> b -> b) -> b -> Set a -> b
foldrSet f z = foldr f z . toList

foldlSet :: (b -> a -> b) -> b -> Set a -> b
foldlSet f z = foldl f z . toList
```

### Реализация классов типов
Моносоединение (`Semigroup`) и моноид (`Monoid`) определены через операцию объединения множества:
```
instance (Eq a, Hashable a) => Semigroup (Set a) where
    (<>) = union

instance (Eq a, Hashable a) => Monoid (Set a) where
    mempty = empty
```

### Eq
Для корректного и эффективного сравнения двух множеств (без зависимости от внутреннего порядка бакетов) реализовано следующее:
```
instance (Eq a, Hashable a) => Eq (Set a) where
    s1 == s2 =
        size s1 == size s2 &&
        all (`member` s2) (toList s1)
```

Сравнение происходит в два шага: 

- Сравниваются размеры множеств (size s1 == size s2)

- Проверяется, что каждый элемент из s1 содержится в s2.

## Тестирование

## Для генерации случайных множеств определён экземпляр Arbitrary:
```
instance (Eq a, Hashable a, Arbitrary a) => Arbitrary (S.Set a) where
  arbitrary = S.fromList <$> arbitrary
```
## Свойства моноида
```
propMonoidLeftId :: (Eq a, Hashable a) => S.Set a -> Bool
propMonoidLeftId a = S.empty `S.union` a == a

propMonoidRightId :: (Eq a, Hashable a) => S.Set a -> Bool
propMonoidRightId a = a `S.union` S.empty == a

propMonoidAssociativity :: (Eq a, Hashable a) => S.Set a -> S.Set a -> S.Set a -> Bool
propMonoidAssociativity a b c =
    a `S.union` (b `S.union` c) == (a `S.union` b) `S.union` c
```

В тестах они вызываются так:
```
main :: IO ()
main = do
  putStrLn "Testing Monoid laws for Set..."
  quickCheck (S.propMonoidLeftId        :: S.Set Int -> Bool)
  quickCheck (S.propMonoidRightId       :: S.Set Int -> Bool)
  quickCheck (S.propMonoidAssociativity :: S.Set Int -> S.Set Int -> S.Set Int -> Bool)
```

## Корректность union:
```
prop_unionMember :: Int -> S.Set Int -> S.Set Int -> Bool
prop_unionMember x a b =
  S.member x (S.union a b) == (S.member x a || S.member x b)
```

## Запуск этих свойств:
```
  putStrLn "Testing size correctness..."
  quickCheck (prop_sizeCorrectness :: [Int] -> Bool)

  putStrLn "Testing insert..."
  quickCheck (prop_insertMember :: Int -> S.Set Int -> Bool)

  putStrLn "Testing delete..."
  quickCheck (prop_deleteNotMember :: Int -> S.Set Int -> Bool)

  putStrLn "Testing union..."
  quickCheck (prop_unionMember :: Int -> S.Set Int -> S.Set Int -> Bool)
  ```
## Результаты
### stacktest
```
Testing Monoid laws for Set ...
+++ OK, passed 100 tests.
+++ OK, passed 100 tests.
+++ OK, passed 100 tests.
Testing size correctness...
+++ OK, passed 100 tests.
Testing insert...
+++ OK, passed 100 tests.
Testing delete...
+++ OK, passed 100 tests.
Testing union...
+++ OK, passed 100 tests.
```
### stackrun
```
Set 1:
[1,2,3,4]
Set 2:
[2,4,5]
Union:
[1,2,3,4,5]
Intersection:
[2,4]
Difference:
[1,3]
Filter (>3) on s1:
[4]
Map (*10) on s1:
[40,10,20,30]
```
# Вывод
В ходе работы была реализована структура данных `Set` на основе отдельной цепочечной хеш-таблицы (`sc-set`), поддерживающая вставку, удаление, фильтрацию, отображение и свёртки. Структура была определена как моноид, а её свойства проверены с помощью property-based тестирования. Работа позволила на практике применить ключевые принципы функционального программирования - неизменяемость, полиморфизм, композицию функций и абстракцию поверх пользовательских типов.
