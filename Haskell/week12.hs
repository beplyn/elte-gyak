module Homework where

filterMapped :: (b -> Bool) -> (a -> b) -> [a] -> [b]
filterMapped p f = filter p . map f

numWithMostDiv :: (Integral a) => [a] -> a
numWithMostDiv = snd . maximum . map (\x -> (length [d | d <- [1 .. x], x `mod` d == 0], x))
