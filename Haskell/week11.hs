module Week11 where

insertWithPredicate :: (a -> a -> Bool) -> a -> [a] -> [a]
insertWithPredicate _ e [] = [e]
insertWithPredicate p e (x : xs)
  | p e x = e : x : xs
  | otherwise = x : insertWithPredicate p e xs

filterMulti :: [(a -> Bool)] -> [a] -> [a]
filterMulti ps xs = filter (\x -> all (\p -> p x) ps) xs

reverseApply :: (Int -> Int) -> Int -> Int
reverseApply f y = head [x | x <- [0 ..], f x == y]

generateList :: (Integer -> a) -> [a]
generateList f = map f [0 ..]
