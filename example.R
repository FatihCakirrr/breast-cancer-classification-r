source("R/models.R")
set.seed(123)
example_row <- data.frame(Age = 50, BMI = 28, Glucose = 140, Insulin = 31,
                          HOMA = 12, Leptin = 45, Adiponectin = 20,
                          Resistin = 19, MCP.1 = 1000)
scores <- score_models(read_coimbra(), example_row)$scores
print(data.frame(Model = colnames(scores), SyntheticScore = as.numeric(scores),
                 Class = 1 + as.integer(scores >= .5)))
message("Synthetic teaching example only. No clinical interpretation.")
