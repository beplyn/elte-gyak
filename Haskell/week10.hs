module Week10 where

data Triple a b c = T a b c
  deriving (Eq, Show)

data Privilege = Unprivileged | Admin
  deriving (Eq, Show)

data Cookie = LoggedIn String Privilege | LoggedOut
  deriving (Eq, Show)

db :: [(String, String, Privilege)]
db = [("dumbledore", "abracadabra", Unprivileged), ("root", "secret", Admin), ("bela", "korte", Unprivileged)]

register :: String -> String -> Cookie -> [(String, String, Privilege)] -> [(String, String, Privilege)]
register user pass (LoggedIn _ Admin) database = (user, pass, Unprivileged) : database
register _ _ _ database = database

getUser :: String -> [(String, String, Privilege)] -> Maybe (String, Privilege)
getUser _ [] = Nothing
getUser target ((user, pass, priv) : xs)
  | target == user = Just (pass, priv)
  | otherwise = getUser target xs

login :: String -> String -> [(String, String, Privilege)] -> Cookie
login user pass database = case getUser user database of
  Just (storedPass, priv) | storedPass == pass -> LoggedIn user priv
  _ -> LoggedOut

passwd :: String -> Cookie -> [(String, String, Privilege)] -> [(String, String, Privilege)]
passwd _ LoggedOut database = database
passwd newPass (LoggedIn target _) database = map update database
  where
    update (user, pass, priv)
      | user == target = (user, newPass, priv)
      | otherwise = (user, pass, priv)

delete :: String -> Cookie -> [(String, String, Privilege)] -> [(String, String, Privilege)]
delete target (LoggedIn _ Admin) database = filter (\(user, _, _) -> user /= target) database
delete _ _ database = database

users :: [(String, String, Privilege)] -> [String]
users database = [user | (user, _, _) <- database]
