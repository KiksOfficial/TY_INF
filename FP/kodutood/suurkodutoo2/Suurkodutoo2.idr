import System.File.ReadWrite

loefailist : String -> IO ()
loefailist failinimi = do file <- readFile failinimi
                          case file of
                              Right content => printLn (content)
                              Left err => printLn err
