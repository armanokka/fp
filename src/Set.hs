module Set (
    Set,
    empty,
    singleton,
    fromList,
    toList,
    insert,
    insertList,
    delete,
    deleteList,
    union,
    difference,
    intersection,
    member,
    notMember,
    size,
    filterSet,
    mapSet,
    foldrSet,
    foldlSet,
    propMonoidLeftId,
    propMonoidRightId,
    propMonoidAssociativity
) where

import qualified SCHashmap as SCH
import Data.Hashable
import Data.List (nub)

newtype Set a = Set (SCH.Table a ())
    deriving (Show)

empty :: Set a
empty = Set SCH.empty

singleton :: (Eq a, Hashable a) => a -> Set a
singleton x = Set (SCH.insert x () SCH.empty)

fromList :: (Eq a, Hashable a) => [a] -> Set a
fromList = insertList empty

toList :: Set a -> [a]
toList (Set table) = map fst (SCH.toList table)

insert :: (Eq a, Hashable a) => a -> Set a -> Set a
insert x (Set table) = Set (SCH.insert x () table)

insertList :: (Eq a, Hashable a) => Set a -> [a] -> Set a
insertList = foldr insert

delete :: (Eq a, Hashable a) => a -> Set a -> Set a
delete x (Set table) = Set (SCH.delete x table)

deleteList :: (Eq a, Hashable a) => Set a -> [a] -> Set a
deleteList = foldl (flip delete)

member :: (Eq a, Hashable a) => a -> Set a -> Bool
member x (Set table) = SCH.member x table

notMember :: (Eq a, Hashable a) => a -> Set a -> Bool
notMember x = not . member x

union :: (Eq a, Hashable a) => Set a -> Set a -> Set a
union (Set t1) (Set t2) =
    Set (SCH.unionWith (\_ _ -> ()) t1 t2)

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

size :: Set a -> Int
size (Set table) = length (SCH.toList table)

filterSet :: (Eq a, Hashable a) => (a -> Bool) -> Set a -> Set a
filterSet p = fromList . filter p . toList

mapSet :: (Eq b, Hashable b) => (a -> b) -> Set a -> Set b
mapSet f = fromList . map f . toList

foldrSet :: (a -> b -> b) -> b -> Set a -> b
foldrSet f z = foldr f z . toList

foldlSet :: (b -> a -> b) -> b -> Set a -> b
foldlSet f z = foldl f z . toList

instance (Eq a, Hashable a) => Eq (Set a) where
    s1 == s2 =
        size s1 == size s2 &&
        all (`member` s2) (toList s1)

instance (Eq a, Hashable a) => Semigroup (Set a) where
    (<>) = union

instance (Eq a, Hashable a) => Monoid (Set a) where
    mempty = empty

propMonoidLeftId :: (Eq a, Hashable a) => Set a -> Bool
propMonoidLeftId a = empty `union` a == a

propMonoidRightId :: (Eq a, Hashable a) => Set a -> Bool
propMonoidRightId a = a `union` empty == a

propMonoidAssociativity :: (Eq a, Hashable a) => Set a -> Set a -> Set a -> Bool
propMonoidAssociativity a b c =
    a `union` (b `union` c) == (a `union` b) `union` c