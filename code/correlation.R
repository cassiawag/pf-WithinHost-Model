library(tidyverse)
library(table1)
library(ggpubr)
library(htmlTable)

data = read_tsv('output/infections_corr26Meb2026.tsv')
data <- data %>%
  mutate(loglod = log10(lod)) %>%
  mutate(logfreq = log10(freq)) %>%
  mutate(log2clones = log2(clones)) %>%
  mutate(week=period/7) %>%
  filter(lod<1000) %>%
  filter(lod>=1)

add.R2 = function(fm1) {
  reduced <- lapply(seq_len(ncol(fm1$model)-1), function(x) update(fm1, terms(fm1)[-x]))
  
  reduced.sse <- sapply(reduced, function(x) deviance(x))
  fm1.sse <- deviance(fm1)
  partial.r2 <- c(0, (reduced.sse - fm1.sse)/reduced.sse)
  fm1.coefs <- cbind(summary(fm1)$coefficients, confint(fm1,level=0.95), partial.r2)
  return(fm1.coefs)
}

calculate_r_squared <- function(predictor_name, response_name, data) {
  model <- lm(paste(response_name, "~", predictor_name), data = data)
  return(summary(model)$r.squared)
}

# Vector of predictor variable names
predictors1 <- c(1, "freq", "lod", "week", "nloci", "clones","skew")
predictors2 <- c(1, "freq", "loglod", "week", "nloci", "clones","skew")
predictors3 <- c(1, "logfreq", "lod", "week", "nloci", "clones","skew")
predictors4 <- c(1, "logfreq", "loglod", "week", "nloci", "clones","skew")
predictors5 <- c(1, "logfreq", "lod", "week", "nloci", "log2clones","skew")
predictors6 <- c(1, "logfreq", "loglod", "week", "nloci", "log2clones","skew")


reg1 = glm(rall ~ freq + lod + week + nloci + clones +skew,data=data)
reg1.coef = add.R2(reg1)
summary(reg1)
uni.r2 <- sapply(predictors1, function(pred) calculate_r_squared(pred, "rall", data))
reg1.coef = cbind(reg1.coef, uni.r2)


reg2 = glm(rall ~ freq + log10(lod) + week + nloci + clones + skew,data=data)
reg2.coef = add.R2(reg2)
summary(reg2)
uni2.r2 <- sapply(predictors2, function(pred) calculate_r_squared(pred, "rall", data))
reg2.coef = cbind(reg2.coef, uni2.r2)


reg3 = glm(rall ~ logfreq + lod + week + nloci + clones + skew,data=data)
reg3.coef = add.R2(reg3)
summary(reg3)
uni3.r2 <- sapply(predictors3, function(pred) calculate_r_squared(pred, "rall", data))
reg3.coef = cbind(reg3.coef, uni3.r2)

reg4 = glm(rall ~ logfreq + loglod + week + nloci + clones + skew,data=data)
reg4.coef = add.R2(reg4)
summary(reg4)
uni4.r2 <- sapply(predictors4, function(pred) calculate_r_squared(pred, "rall", data))
reg4.coef = cbind(reg4.coef, uni4.r2)

reg5 = glm(rall ~ logfreq + lod + week + nloci + log2clones + skew,data=data)
reg5.coef = add.R2(reg5)
summary(reg5)
uni5.r2 <- sapply(predictors5, function(pred) calculate_r_squared(pred, "rall", data))
reg5.coef = cbind('variable'=rownames(reg5.coef),reg5.coef, uni5.r2)

reg6 = glm(rall ~ logfreq + loglod + week + nloci + log2clones + skew,data=data)
reg6.coef = add.R2(reg6)
summary(reg6)
uni6.r2 <- sapply(predictors6, function(pred) calculate_r_squared(pred, "rall", data))
reg6.coef = cbind('variable'=rownames(reg6.coef),reg6.coef, uni6.r2)

## Reg6 seems to fit the best

reg1.coef
reg2.coef
reg3.coef
reg4.coef
reg5.coef
reg6.coef

formatted <- as_tibble(reg6.coef) %>%
  filter(variable != '(Intercept)') %>%
  rename(Variable=variable) %>%
  mutate(Estimate = txtRound(Estimate,digits=3)) %>%
  mutate(`2.5 %` = txtRound(`2.5 %`,digits=3)) %>%
  mutate(`97.5 %` = txtRound(`97.5 %`,digits=3)) %>%
  mutate(`Partial R2` = txtRound(partial.r2,digits=2)) %>%
  mutate(`Univariate R2` = txtRound(uni6.r2,digits=2)) %>%
  dplyr::select(Variable, Estimate, `2.5 %`, `97.5 %`, `Univariate R2`,`Partial R2`)


ggtexttable(formatted, rows = NULL, theme = ttheme("light"))

data %>%
  ggplot(aes(x=avgActualInfections/avgEstimatedInfections, y=rall)) +
  geom_point(alpha=0.05) +
  ylab('Correlation between actual and estimated infections')






