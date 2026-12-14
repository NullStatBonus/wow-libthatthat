local lib=LibStub("LibThatThat-1.0")
assert(lib.MoneyCopper(2,3,4)==20304)
for _,amount in ipairs({0,1,99,100,10001,99999999,9007199254740991}) do
    assert(lib.MoneyCopper(lib.MoneyParts(amount))==amount)
end
for _,bad in ipairs({-1,0.5,math.huge,0/0,"1e2",false}) do
    assert(not lib.MoneyCopper(bad,0,0))
    assert(not lib.MoneyParts(bad))
end
assert(not lib.MoneyCopper(0,100,0) and not lib.MoneyCopper(0,0,100))
assert(not lib.MoneyCopper(900719925474,9,92))
print("independent money fields passed")
