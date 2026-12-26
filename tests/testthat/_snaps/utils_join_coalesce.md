# join coalesce function works

    Code
      left1 <- join_coalesce(x, y, by = c(id1 = "id2"))
    Condition
      Warning:
      Join `by` keys in x have NAs
      Join `by` keys in y have NAs
    Code
      left2 <- join_coalesce(x, y, by.x = "id1", by.y = "id2")
    Condition
      Warning:
      Join `by` keys in x have NAs
      Join `by` keys in y have NAs
    Code
      inner1 <- join_coalesce(x, y, by = c(id1 = "id2"), type = "inner")
    Condition
      Warning:
      Join `by` keys in x have NAs
      Join `by` keys in y have NAs
    Code
      full1 <- join_coalesce(x, y, by = c(id1 = "id2"), type = "full")
    Condition
      Warning:
      Join `by` keys in x have NAs
      Join `by` keys in y have NAs

# join_coalesce() never matches NA in any of several keys

    Code
      left <- join_coalesce(x, y, by = by)
    Condition
      Warning:
      Join `by` keys in x have NAs
      Join `by` keys in y have NAs
    Code
      inner <- join_coalesce(x, y, by = by, type = "inner")
    Condition
      Warning:
      Join `by` keys in x have NAs
      Join `by` keys in y have NAs
    Code
      full <- join_coalesce(x, y, by = by, type = "full")
    Condition
      Warning:
      Join `by` keys in x have NAs
      Join `by` keys in y have NAs

