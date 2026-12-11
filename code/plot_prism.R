library(tidyverse)
library(lubridate)



#prism.filt %>%
#  mutate(logmeir = log10(meir)) %>%
#  ggplot(aes(x=logmeir)) +
#           geom_histogram() +
#           theme_minimal()

## Simulate LAMP parasite densities
#to_sim = nrow(prism.filt[(prism.filt$parasitedensity==0 & prism.filt$anyparasites=="Yes"),])
#jittered_lamp = runif(to_sim,10,100)  
#prism.filt[(prism.filt$parasitedensity==0 & prism.filt$anyparasites=="Yes"),]$merged_pardens = jittered_lamp

## Functions
get_cases = function(df) {
  if ('immunityType' %in% colnames(df)) {
    df %>%
      filter(symptomatic=='Yes') %>%
      group_by(cohortid,ageyr,immunityType) %>%#,tLength) %>%
      tally() -> cases
  } else {
    df %>%
      filter(symptomatic=='Yes') %>%
      group_by(cohortid,ageyr) %>%
      tally() -> cases
  }
  return(cases)
}

get_symp = function(df) {
  if ('immunityType' %in% colnames(df)) {
    df %>%
      #filter(anyparasites=="Yes") %>%
      filter(merged_pardens>1,na.rm=TRUE) %>%
      #filter(visittype=="Routine") %>%
      group_by(cohortid,ageyr,immunityType) %>%#,tLength) %>%
      summarise(n=n(), symp = sum(symptomatic=='Yes')) %>%
      mutate(persymp = symp/n) -> final
  } else {
    df %>%
      filter(merged_pardens>1,na.rm=TRUE) %>%
      #filter(visittype=="Routine") %>%
      group_by(cohortid,ageyr) %>%
      summarise(n=n(), symp = sum(symptomatic=='Yes')) %>%
      mutate(persymp = symp/n) -> final
  }
  return(final)
}

get_parasitepos_routine = function(df) {
  if ('immunityType' %in% colnames(df)) {
    df %>%
      filter(symptomatic=="No") %>%
      group_by(cohortid,ageyr,immunityType) %>%#,tLength) %>%
      summarise(n=n(), pos = sum(merged_pardens>1,na.rm=TRUE)) %>%
      mutate(pp = pos/n) -> final
  } else {
    df %>%
      filter(visittype=="Routine" | (visittype=="Enrollment" & malaria=="No malaria")) %>%
      #filter(visittype!="Not routine" | malaria!="No malaria") %>%
      group_by(cohortid,ageyr) %>%
      summarise(n=n(), pos = sum(merged_pardens>1,na.rm=TRUE)) %>%
      mutate(pp = pos/n) -> final
  }
  return(final)
}

get_parasitepos = function(df) {
  if ('immunityType' %in% colnames(df)) {
    df %>%
      filter(symptomatic=='No') %>%
      group_by(cohortid,ageyr,immunityType) %>%#,tLength) %>%
      summarise(n=n(), pos = sum(merged_pardens>1)) %>%
      mutate(pp = pos/n) -> final
  } else {
    df %>%
      filter(symptomatic=='No') %>%
      group_by(cohortid,ageyr) %>%
      summarise(n=n(), pos = sum(merged_pardens>1)) %>%
      mutate(pp = pos/n) -> final
  }
  return(final)
}

#################################
# Load and clean data
prism <- read_tsv('data/prism_allVisits_eir.tsv')
sims <- read_tsv('output/simulated_visits_84_Mar2026_unchanged.tsv') 
sims.compare <- read_tsv('output/simulated_visits_84_Mar2026.tsv') %>%
  mutate(immunityType = paste0(immunityType,'_new'))


sims$ageyr = ceiling(sims$age)
sims.compare$ageyr = ceiling(sims.compare$age)
## Filter prism
prism.filt <- prism %>%
  filter(age<=8) %>%
  filter(date <= '2014-11-30') %>%
  filter(malariacat !='Blood smear not indicated' & malariacat!='Blood smear indicated but not done') %>%
  #mutate(LAMP = replace_na(LAMP,'missing')) %>%
  #mutate(anyparasites = if_else(parasitedensity >0| LAMP == 'Positive',"Yes","No")) %>%
  mutate(symptomatic = if_else(malaria!='No malaria',"Yes", "No")) %>%
  mutate(ageyr = ceiling(age)) #%>%
#mutate(merged_pardens = parasitedensity) 

median(prism.filt$meir,na.rm=TRUE)

## Plot cases
prism.cases = get_cases(prism.filt)
sims.cases = get_cases(sims)
sims.compare.cases = get_cases(sims.compare)

sims.cases = rbind(sims.cases,sims.compare.cases)

prism.cases$immunityType = 'prism' 

cases = rbind(prism.cases,sims.cases,sims.cases.compare)

prism.pSymp = get_symp(prism.filt)
sims.pSymp = get_symp(sims)
sims.compare.psymp = get_symp(sims.compare)

sims.pSymp=rbind(sims.pSymp,sims.compare.psymp)

prism.parasitePos = get_parasitepos(prism.filt)
prism.parasitePosRoutine = get_parasitepos_routine(prism.filt)
sims.parasitePos = get_parasitepos(sims)
sims.compare.parasitePos = get_parasitepos(sims.compare)

sims.parasitePos = rbind(sims.parasitePos,sims.compare.parasitePos)

sims = rbind(sims,sims.compare)


ggplot(data=prism.cases,aes(x=ageyr,y=n)) +
  geom_smooth(method='loess',color='black',alpha=0.5,k=5) +
  geom_smooth(data=sims.cases,aes(fill=immunityType,color=immunityType),alpha=0.5,method='loess') +
  scale_color_manual(values=c('#0386DD','orange','#4A198F','green'))+ 
  scale_fill_manual(values=c('#0386DD','orange','#4A198F','green')) + 
  ylab('Cases per year') +
  xlab('Age') +
  xlim(2,8) +
  theme_minimal() +
  theme(
        axis.title.x = element_text(size = 14, family= 'Helvetica'),
        axis.title.y = element_text(size = 14, family= 'Helvetica'),
        axis.text.x = element_text(size = 10, family= 'Helvetica'),                  # X-axis tick label font size
        axis.text.y = element_text(size = 10, family= 'Helvetica')              # Legend text font size
      )
  # +
  #facet_grid(. ~tLength)

## Plot pdens
ggplot(data=prism.filt[(prism.filt$anyparasites=="Yes"),],aes(x=age,y=merged_pardens)) +
  geom_smooth(method='loess',color='black',alpha=0.5) +
  #stat_summary(fun="median",geom="smooth",method="loess",color='black') +
  geom_smooth(data=sims[sims$merged_pardens>0,], aes(fill=immunityType,color=immunityType),alpha=0.5) +
  scale_y_log10() +
  ylab('Parasites/uL') +
  scale_color_manual(values=c('#0386DD','orange','#4A198F','green'))+ 
  scale_fill_manual(values=c('#0386DD','orange','#4A198F','green')) + 
  xlab('Age') +
  xlim(1,8) +
  theme_minimal() +
  theme(
        axis.title.x = element_text(size = 14, family= 'Helvetica'),
        axis.title.y = element_text(size = 14, family= 'Helvetica'),
        axis.text.x = element_text(size = 10, family= 'Helvetica'),                  # X-axis tick label font size
        axis.text.y = element_text(size = 10, family= 'Helvetica')              # Legend text font size
  )
# +
#facet_grid(. ~tLength)'

## Plot perSymp
ggplot(data=prism.pSymp,aes(x=ageyr,y=persymp*100)) +
  geom_smooth(method='loess',color='black',alpha=0.5) +
  geom_smooth(method='loess',data=sims.pSymp,aes(fill=immunityType,color=immunityType),alpha=0.5) +
  ylab('% symptomatic\ninfections') +
  scale_color_manual(values=c('#0386DD','orange','#4A198F','green'))+ 
  scale_fill_manual(values=c('#0386DD','orange','#4A198F','green')) + 
  xlab('Age') +
  #xlim(2,8) +
  theme_minimal()# +
  #theme(legend.position = 'none') +
  #facet_grid(. ~tLength)
#ggsave("figs/fig2/persymp_age.pdf", width = 1.875, height = 1.5, dpi = 300)
## Plot parasite (+)

ggplot(data=prism.parasitePos,aes(x=ageyr,y=pp*100)) +
  #geom_smooth(method='loess',color='black',alpha=0.5) +
  geom_smooth(data=sims.parasitePos,aes(fill=immunityType,color=immunityType),alpha=0.5) +
  geom_smooth(data=prism.parasitePosRoutine,alpha=0.5,color='black', method='loess') +
  #geom_point(data=prism.parasitePos,alpha=0.01,color='blue') +
  #stat_summary(fun="median",geom="smooth",color='black',se=TRUE) +
  #stat_summary(data=sims.pSymp,aes(fill=immunityType,color=immunityType), fun="median",geom="smooth",) +
  scale_color_manual(values=c('#0386DD','orange','#4A198F','green'))+ 
  scale_fill_manual(values=c('#0386DD','orange','#4A198F','green')) + 
  ylab('% parasite(+)\nvisits') +
  xlab('Age') +
  xlim(2,8) +
  #ylim(0,100) +
  theme_minimal() +
  theme(
        axis.title.x = element_text(size = 14, family= 'Helvetica'),
        axis.title.y = element_text(size = 14, family= 'Helvetica'),
        axis.text.x = element_text(size = 10, family= 'Helvetica'),                  # X-axis tick label font size
        axis.text.y = element_text(size = 10, family= 'Helvetica')              # Legend text font size
  )
# +
#facet_grid(. ~tLength)



##################
ggplot(data=prism.cases,aes(x=ageyr,y=n)) +
  geom_smooth(method='loess',color='black',alpha=0.5,k=5) +
  geom_smooth(data=sims.cases,aes(fill=immunityType,color=immunityType),alpha=0.5,method='loess') +
  scale_color_manual(values=c('#0386DD','#4A198F'))+ 
  scale_fill_manual(values=c('#0386DD','#4A198F')) + 
  ylab('Cases per year') +
  xlab('Age') +
  xlim(2,8) +
  theme_minimal() +
  theme(legend.position = 'none',
        axis.title.x = element_text(size = 14, family= 'Helvetica'),
        axis.title.y = element_text(size = 14, family= 'Helvetica'),
        axis.text.x = element_text(size = 10, family= 'Helvetica'),                  # X-axis tick label font size
        axis.text.y = element_text(size = 10, family= 'Helvetica')              # Legend text font size
  )
# +
#facet_grid(. ~tLength)
ggsave("figs/fig3/cases_age.pdf", width = 2, height = 1.7, dpi = 300)


## Plot pdens
ggplot(data=prism.filt[(prism.filt$anyparasites=="Yes"),],aes(x=age,y=merged_pardens)) +
  geom_smooth(method='loess',color='black',alpha=0.5) +
  #stat_summary(fun="median",geom="smooth",method="loess",color='black') +
  geom_smooth(data=sims[sims$merged_pardens>0,], aes(fill=immunityType,color=immunityType),alpha=0.5) +
  scale_y_log10() +
  ylab('Parasites/uL') +
  scale_color_manual(values=c('#0386DD','#4A198F')) + 
  scale_fill_manual(values=c('#0386DD','#4A198F')) + 
  xlab('Age') +
  xlim(1,8) +
  theme_minimal() +
  theme(legend.position = 'none',
        axis.title.x = element_text(size = 14, family= 'Helvetica'),
        axis.title.y = element_text(size = 14, family= 'Helvetica'),
        axis.text.x = element_text(size = 10, family= 'Helvetica'),                  # X-axis tick label font size
        axis.text.y = element_text(size = 10, family= 'Helvetica')              # Legend text font size
  )
# +
#facet_grid(. ~tLength)
ggsave("figs/fig3/pdens_age.pdf", width = 2, height = 1.7, dpi = 300)

## Plot perSymp
ggplot(data=prism.pSymp,aes(x=ageyr,y=persymp*100)) +
  geom_smooth(method='loess',color='black',alpha=0.5) +
  geom_smooth(method='loess',data=sims.pSymp,aes(fill=immunityType,color=immunityType),alpha=0.5) +
  ylab('% symptomatic\ninfections') +
  scale_color_manual(values=c('#0386DD','#4A198F')) + 
  scale_fill_manual(values=c('#0386DD','#4A198F')) + 
  xlab('Age') +
  #xlim(2,8) +
  theme_minimal()# +
#theme(legend.position = 'none') +
#facet_grid(. ~tLength)
#ggsave("figs/fig2/persymp_age.pdf", width = 1.875, height = 1.5, dpi = 300)
## Plot parasite (+)

ggplot(data=prism.parasitePos,aes(x=ageyr,y=pp*100)) +
  #geom_smooth(method='loess',color='black',alpha=0.5) +
  geom_smooth(data=sims.parasitePos,aes(fill=immunityType,color=immunityType),alpha=0.5) +
  geom_smooth(data=prism.parasitePosRoutine,alpha=0.5,color='black', method='loess') +
  #geom_point(data=prism.parasitePos,alpha=0.01,color='blue') +
  #stat_summary(fun="median",geom="smooth",color='black',se=TRUE) +
  #stat_summary(data=sims.pSymp,aes(fill=immunityType,color=immunityType), fun="median",geom="smooth",) +
  scale_color_manual(values=c('#0386DD','#4A198F')) + 
  scale_fill_manual(values=c('#0386DD','#4A198F')) + 
  ylab('% parasite(+)\nvisits') +
  xlab('Age') +
  xlim(2,8) +
  #ylim(0,100) +
  theme_minimal() +
  theme(legend.position = 'none',
        axis.title.x = element_text(size = 14, family= 'Helvetica'),
        axis.title.y = element_text(size = 14, family= 'Helvetica'),
        axis.text.x = element_text(size = 10, family= 'Helvetica'),                  # X-axis tick label font size
        axis.text.y = element_text(size = 10, family= 'Helvetica')              # Legend text font size
  )
# +
#facet_grid(. ~tLength)
ggsave("figs/fig3/ppos_age.pdf", width = 2.3, height = 1.7, dpi = 300)





