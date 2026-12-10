# Data Dictionary - Officials

| field | data_type | description |
|:---|:---|:---|
| game_id | character | A human-readable game ID. It consists of: the season, an underscore, the two-digit week number, an underscore, the away team, an underscore, the home team. This is the primary identifier for a given game and is also used in various nflverse dataframes. |
| official_name | character | Name of the official as First Last, spelled as in the NFL’s official game reports. Names are not checked, so one person can appear with different spellings. Rare combined entries (e.g. two replay officials) are one name. |
| position | character | Position of the official as named in the source: Referee, Umpire, Head Linesman (until 2016) or Down Judge (from 2017), Line Judge, Field Judge, Side Judge, Back Judge, Replay Official, and Video Operator (mostly 2001-2007). |
| jersey_number | integer | Jersey number of the official. NA if the source has none, e.g. for most games of 2001 and for replay officials. |
| official_id | character | nflverse ID of the official, OFF followed by 4 digits (e.g. OFF0001). It identifies one spelling of a name and is usually, but not guaranteed, one person. IDs of spellings that are merged later are retired and never reused. |
| season | integer | The year of the NFL season. This represents the whole season, so regular season games that happen in January as well as playoff games will occur in the year after this number. |
| season_type | character | REG for regular season games, POST for playoff games. |
| week | integer | The week of the NFL season the game occurs in. |
