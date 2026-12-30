library(forcats)
library(tidyverse)
library(viridis)
library(ggrepel)
library(ggwordcloud)

build_next <- read.delim("build_next.txt") |> pull(deck)
sample(build_next,1)

# If you don't wan to edit your decks from within R, you can import any table with the same column names. 
Decks<-read.csv("Decks.csv",quote="",stringsAsFactors=F,header=T) |>  
  mutate(won=ifelse(is.na(won),0,won),
         draw=ifelse(is.na(draw),0,draw),
         lost=ifelse(is.na(lost),0,lost)) |> 
  mutate(played=won+draw+lost) |> 
  arrange(commander) 

# pull lists 
decklists <- list.files("./Decks",pattern="*.txt", full.names=TRUE) |> 
map(\(x) read_delim(x, delim = ";", col_names = FALSE)) |>
  (\(lst) set_names(lst, map_chr(lst, \(df) as.character(df[[1, 1]]))))()

decklists <- decklists |> 
  map(\(df) {
    df |>
  mutate(
    section = case_when(
      if_any(everything(), \(x) x == "in")  ~ "in",
      if_any(everything(), \(x) x == "out") ~ "out",
      row_number() == 1                     ~ "name",
      row_number() == 2                     ~ "commander",
      row_number() == 3                     ~ "list",
      if_any(everything(), \(x) x == "tokens") ~ "tokens",
    )
  ) |>
  fill(section, .direction = "down")
  })

colour_lookup <- as.data.frame(rbind(
  c("White",T,F,F,F,F),
  c("Blue",F,T,F,F,F),
  c("Black",F,F,T,F,F),
  c("Red",F,F,F,T,F),
  c("Green",F,F,F,F,T),
  c("Azorius",T,T,F,F,F),
  c("Dimir",F,T,T,F,F),
  c("Rakdos",F,F,T,T,F),
  c("Gruul",F,F,F,T,T),
  c("Selesnya",T,F,F,F,T),
  c("Orzhov",T,F,T,F,F),
  c("Izzet",F,T,F,T,F),
  c("Golgari",F,T,F,T,F),
  c("Boros",T,F,F,T,F),
  c("Simic",F,T,F,F,T),
  c("Bant",T,T,F,F,T),
  c("Esper",T,T,T,F,F),
  c("Grixis",F,T,T,T,F),
  c("Jund",F,F,T,T,T),
  c("Naya",T,F,F,T,T),
  c("Abzan",T,F,T,F,T),
  c("Jeskai",T,T,F,T,F),
  c("Sultai",F,T,T,F,T),
  c("Mardu",T,F,T,T,F),
  c("Temur",F,T,F,T,T),
  c("Artifice",T,T,T,T,F),
  c("Chaos",F,T,T,T,T),
  c("Aggression",T,F,T,T,T),
  c("Altruism",T,T,F,T,T),
  c("Growth",T,T,T,F,T),
  c("WUBRG",T,T,T,T,T)))
names(colour_lookup) <- c("identity","W","U","B","R","G")
decks <- merge(Decks,colour_lookup,on=c("identity"))

# colour distibution
W<-decks |> 
  filter(W==TRUE) |> 
  count() |> 
  pull(n)
U<-decks |> 
  filter(U==TRUE)|>
  count()|>
  pull(n)
B<-decks|>
  filter(B==TRUE)|>
  count()|>pull(n)
R<-decks|>
  filter(R==TRUE)|>
  count()|>
  pull(n)
G<-decks|>
  filter(G==TRUE)|>
  count()|>
  pull(n)
colour<-c(W,U,B,R,G)
identity<-c("W","U","B","R","G")
colours<-cbind(colour,identity)
colours<-as.data.frame(colours)
colours<-colours|>mutate(colour=as.numeric(colour))
col<-colours|>ggplot(aes(x="",colour,fill=identity))+
          geom_bar(stat="identity", width=1)+
          theme(axis.title.x=element_blank(),
                axis.text.x=element_blank(),
                axis.text.y=element_blank(),
                axis.ticks.y=element_blank())+
  xlab("")+
  coord_polar("y", start=0)+
            scale_fill_manual("Colour Pie", values = c("W"=rgb(249,250,185,maxColorValue=255),"U"=rgb(14,104,171,maxColorValue=255),"B"=rgb(21,11,0,maxColorValue=255),"R"=rgb(211,32,42,maxColorValue=255),"G"=rgb(0,115,62,maxColorValue=255)),labels=c("Black","Green","Red","Blue","Whie"))
 col 
 ggsave("col.png")

#deck stats 
low_decks <- decks|>
  filter(played != 0 & type!="Unfinished" & bracket %in% c("low","1","2")) |> 
  arrange(played)
low_games<- ggplot(low_decks,aes(played,reorder(deck,played),fill=played))+
        geom_bar(stat="identity")+
        scale_fill_viridis_c()+
        scale_x_continuous(breaks=0:max(low_decks$played))+
        ylab("decks")+
        theme_bw()+
        theme(legend.position="none")
mid_decks <- decks|>
  filter(played != 0 & type!="Unfinished" & bracket %in% c("mid","3")) |> 
  arrange(played)
mid_games<- ggplot(mid_decks,aes(played,reorder(deck,played),fill=played))+
  geom_bar(stat="identity")+
  scale_fill_viridis_c()+
  scale_x_continuous(breaks=0:max(mid_decks$played))+
  ylab("decks")+
  theme_bw()+
  theme(legend.position="none")
high_decks <- decks|>
  filter(played != 0 & type!="Unfinished" & bracket %in% c("high","4")) |> 
  arrange(played)
high_games<- ggplot(high_decks,aes(played,reorder(deck,played),fill=played))+
  geom_bar(stat="identity")+
  ylab("decks")+
  scale_fill_viridis_c()+
  theme_bw()+
  theme(legend.position="none")
low_games
mid_games
high_games
ggsave(low_games,filename ="played_low_power.png",width=3000,height =2255, dpi=300,units="px",device='png')
ggsave(mid_games,filename ="played_mid_power.png",width=3000,height =2255, dpi=300,units="px",device='png')
ggsave(high_games,filename ="played_high_power.png",width=3000,height =2255, dpi=300,units="px",device='png')

decks|>
  group_by(bracket)|>
  count()
# playable decks
decks|>
  filter(type!="Unfinished")|>
  count()


# win stats 
games <- decks |> filter(played>4) |> mutate(win=(won+0.5*draw)/played) |> arrange(-win)
total <- games |> group_by(type) |> summarise(max_played=max(played))

x_vals <- seq(0,max(games$played),by=1)
LGSplay <- games |> filter(type=="LGS") |>  
  ggplot(aes(x=lost,y=won,label=commander)) +
  annotate("ribbon",x = x_vals,ymin = 0.20 * x_vals + 0,ymax = 0.50 * x_vals + 0,fill = "pink")+
  geom_point(aes(size=played,colour=bracket,fill=commander))+
  scale_x_continuous(limits = c(0,total |> filter(type=="LGS") |> pull(max_played)))+
  scale_y_continuous(limits = c(0,total |> filter(type=="LGS") |> pull(max_played)))+
  geom_text_repel(aes(label = commander),size=4,vjust = -1,max.overlaps = 25)+
  scale_colour_viridis_d(option="mako",begin=0,end=0.5)+
  theme_classic()+
  theme(legend.position = "none")
LGSplay 
ggsave("LGSplay.png")


# cEDH stats 
cEDH_total <- max(games[games$type=="cEDH",]$played)
cEDH <- decks |> filter(type=='cEDH') |> mutate(win=(won+0.5*draw)/played) |> arrange(-win)
cEDH_results <- ggplot(cEDH, aes(x=lost,y=won,label=commander)) +
                  annotate("ribbon",x = x_vals,ymin = 0.20 * x_vals,ymax = x_vals ,fill = "pink")+
                  geom_point(aes(size=played,colour=commander))+
                  geom_abline(slope=0.4,intercept=0)+
                  scale_x_continuous(limits = c(0,total |> filter(type=="cEDH") |> pull(max_played)))+
                  scale_y_continuous(limits = c(0,total |> filter(type=="cEDH") |> pull(max_played)))+
                  geom_text_repel(aes(label = commander),size=4,vjust = -1,max.overlaps = 21)+
  scale_colour_viridis_d(option="mako",begin=0,end=0.5)+
                  theme_classic()+
                  theme(legend.position = "none")
cEDH_results
ggsave('cEDH_results.png')


buildme<-decks|>filter(type=="Unfinished")|>pull(commander)
sample(buildme, 1)
# wishlist (This is currently a little behind)

artists<-decks|>separate_rows(artist,sep='&')|>group_by(artist)|>summarise(n=n())|>arrange(desc(n))


art <-  artists |> 
  ggplot(aes(label = artist,color=artist,size=n)) +
  geom_text_wordcloud() +
  scale_size_area(max_size = 5)+
  theme_minimal()
art
ggsave('artists.png')
# search for a specific artist 
decks|>filter(str_detect(artist,"Greg Staples"))|>arrange(commander)|>pull(commander) 

# filter by colour
decks|>filter(U==T&W==T)|>pull(commander)

# planes
planes <- decks |> 
  separate_rows(plane,sep='&') |> 
  drop_na() |> 
  group_by(plane) |> 
  summarise(n=n()) |>
  mutate(prop=n/nrow(decks))

locations <- planes |> 
ggplot(aes(label = plane,color=plane,size=n)) +
  geom_text_wordcloud() +
  scale_size_area(max_size = 15)+
  theme_minimal()+
  scale_colour_viridis_d(option="plasma")
locations 
ggsave('locations.png')

# themes 
deck_themes <- decks |> separate_rows(themes,sep='&') |> drop_na() |> group_by(themes) |> summarise(n=n()) |> arrange(-n)
deck_themes


themes_plot<-ggplot(deck_themes, aes(label = themes,color=themes,size=n)) +
  geom_text_wordcloud() +
  scale_size_area(max_size = 10)+
  theme_minimal()+
  scale_colour_viridis_d(option="turbo")
themes_plot
ggsave('worldcloud.png')

write.csv(Decks |> arrange(commander),"decks.csv",row.names = F,quote = F) # if you change the csv in here, remember to export it again 
  