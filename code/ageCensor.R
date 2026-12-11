
library(tidyverse)
#library(ggpubr)
#library(lme4)
library(mgcv)

# Change wd
setwd("~/Work/projects/malaria/pf-longitudinal-antigens/immunity-sims/pf-tent/")

df = read_tsv('output/simultated_infectionsFeb2026.tsv')

df %>%
  filter(period==84) %>%
  filter(lod==100) %>%
  filter(age>=180) %>%
  #filter(age<=(5*365)) %>%
  ggplot(aes(y=logPdens,x=infectNumberEstimate)) +
  geom_point(alpha=0.1) +
  
  geom_smooth(method='gam') +
  theme_minimal()

df %>%
  filter(age>=180) %>%
  ggplot(aes(y=logPdens,x=infectNumberEstimate)) +
  geom_point(alpha=0.1) +
  geom_smooth(method='gam') +
  theme_minimal()

df %>%
  filter(period==84) %>%
  filter(lod==10) %>%
  filter(age>=180) %>%
  ggplot(aes(y=logPdens,x=infectNumberEstimate)) +
  geom_smooth(method='gam',color='black') +
  geom_smooth(data=df[(df$age>=180)&(df$age<(6.5*365))&(df$lod==10) &(df$period==84),],color='blue',method='gam') +
  geom_smooth(data=df[(df$age>=180)&(df$age<(5.5*365))&(df$lod==10) &(df$period==84),],color='red',method='gam') +
  geom_smooth(data=df[(df$age>=180)&(df$age<(4.5*365))&(df$lod==10) &(df$period==84),],color='green',method='gam') +
  geom_smooth(data=df[(df$age>=180)&(df$age<(3.5*365))&(df$lod==10) &(df$period==84),],color='orange',method='gam') +
  geom_smooth(data=df[(df$age>=180)&(df$age<(2.5*365))&(df$lod==10) &(df$period==84),],color='purple',method='gam') +
  geom_smooth(data=df[(df$age>=180)&(df$age<(1.5*365))&(df$lod==10) &(df$period==84),],color='yellow',method='gam')

#dee5f3
#001f5a
breaks = c(5,10,50,100,500,1000)

df %>%
  filter(period==84) %>%
  filter(lod<=1000) %>%
  filter(lod>=5) %>%
  filter(age>=90) %>%
  filter(infectNumberEstimate<=23) %>%
  ggplot(aes(y=logPdens,x=infectNumberEstimate,color=lod,fill=lod,group=lod)) +
  geom_smooth(method='gam',size=2) +
  theme_bw() +
  scale_color_steps(trans = "log10",low = "#FDEBAF", high = "#001E6F",breaks = breaks, 
                    limits = c(5,1001),name = 'Limit of\ndetection\n(parasites/uL)',right=FALSE,
                    show.limits=FALSE) +
  scale_fill_steps(trans = "log10",low = "#FDEBAF", high = "#001E6F",breaks = breaks,
                   limits = c(5,1001),name='Limit of\ndetection\n(parasites/uL)', right=FALSE,
                   show.limits=FALSE) +
  xlab('Estimated infection number') +
  ylab('Log10(Parasite density)') +
  theme(
    panel.border = element_rect(color = "black", size = 1),
    panel.grid.major = element_blank(),
    panel.grid.minor = element_blank(),
    panel.background = element_rect(fill = "white", color = NA)
  ) +
  scale_x_continuous(expand = c(0, 0)) +
  scale_y_continuous(expand = c(0, 0))
ggsave('figs/fig5/pdens_estimated_lod.pdf',dpi=300,width=3.75,height=2.2)


breaksPeriod = c(14,28,56,84)

df %>%
  filter(lod==500) %>%
  filter(age>=90) %>%
  filter(infectNumberEstimate<=23) %>%
  ggplot(aes(y=logPdens,x=infectNumberEstimate,color=period,fill=period,group=period)) +
  geom_smooth(method='gam',size=2) +
  #geom_point() +
  theme_bw() +
  scale_color_steps(low = "#AAFFDD", high = "#0014EC",breaks = breaksPeriod,limits=c(14,100),
                   name='Days between\nroutine visits',right=FALSE) +
  scale_fill_steps(low = "#AAFFDD", high = "#0014EC",breaks = breaksPeriod,limits=c(14,100),
                   name='Days between\nroutine visits',right=FALSE) +
  
  xlab('Estimated infection number') +
  ylab('Log10(Parasite density)') +
  theme(
    panel.border = element_rect(color = "black", size = 1),
    panel.grid.major = element_blank(),
    panel.grid.minor = element_blank(),
    panel.background = element_rect(fill = "white", color = NA)
  ) +
  scale_x_continuous(expand = c(0, 0)) +
  scale_y_continuous(expand = c(0, 0)) 

ggsave('figs/fig5/pdens_estimated_period.pdf',dpi=300,width=3.75,height=2.2)




       