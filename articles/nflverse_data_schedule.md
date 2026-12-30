# nflverse Data Update and Availability Schedule

`nflreadr` provides a wide range of NFL related data. This is powered by
an extensive, automated data infrastructure. This article explains when
new data becomes available, as this is a pressing question for many
nflverse users, especially right before the start of a season.

## When does my data update?

The update schedule of every nflverse data workflow is on the
**[nflverse status page](https://status.nflverse.com/#schedule)**. It is
built from the schedule that actually starts the workflows, so it is
always up to date. For each dataset, it shows:

- every time the workflow runs, in your own time zone (or New York time
  or UTC),
- when it runs next, and how long a run usually takes,
- when it ran last, and whether that run worked.

Use the filter to find a dataset, for example
<https://status.nflverse.com/?q=injuries#schedule>. The [Data
releases](https://status.nflverse.com/#releases) section of the same
page shows when each release last received new files.

A scheduled run does not always bring new data: the workflows only
upload what changed, and many of them depend on when the original source
publishes its data. The sections below explain what the schedule can’t
tell you.

## nflverse Play-by-Play Data

There are three ways to obtain nflverse pbp data.

1.  We recommend using
    [`nflreadr::load_pbp()`](https://nflreadr.nflverse.com/reference/load_pbp.md)
    or `nflfastR::load_pbp()` as the primary method of retrieving pbp
    data. This uses our automated data infrastructure to download clean
    data, which we update after each game window during the season (see
    the
    [schedule](https://status.nflverse.com/?q=play-by-play#schedule)).
2.  If this is not quick enough, `nflfastR::build_nflfastR_pbp()` parses
    raw pbp json files we save, **usually available within 15 minutes
    after a game has ended**.
3.  If you have a SQL database, `nflfastR::update_db()` helps maintain a
    pbp database. It uses `nflfastR::build_nflfastR_pbp()` so can be run
    on the same schedule (i.e. within 15 minutes after a game has
    ended).

In all cases, we recommend updating the data again on Thursday, after
the morning update (it starts at 5 AM New York time). By then, it
includes the stat corrections that the NFL usually makes from Monday to
Wednesday, so Thursday’s
[`load_pbp()`](https://nflreadr.nflverse.com/reference/load_pbp.md) is
the cleanest data we have. Later corrections follow with the update a
week later.

## nflverse Player and Team Stats

[Player
stats](https://nflreadr.nflverse.com/reference/load_player_stats.html)
and [Team
stats](https://nflreadr.nflverse.com/reference/load_team_stats.html) are
computed by the same workflow as play-by-play data, so they update at
the same times.

At the moment, it is not possible to speed up this process with a
function in nflfastR. Even `nflfastR::calculate_stats` requires
automated data. If this is too slow for you, please contact us on
[nflverse discord](https://discord.com/invite/5Er2FBnnQa). If there is
high demand, this may be adjusted.

## nflverse-FTN Charting Data

[FTN charting
data](https://nflreadr.nflverse.com/reference/load_ftn_charting.html)
updates several times a day during the season. The actual availability
of new data depends on the update schedule of FTN.

## nflverse Participation Data

[Participation
data](https://nflreadr.nflverse.com/reference/load_participation.html)
prior to 2023 is from NFL NGS. The data source died during the 2023
season.

Participation data from 2023 onwards is courtesy of FTN and is provided
**after all post-season games are completed**. It does not update during
the season!

## nflverse Game/Schedule Data

[Game/Schedule
data](https://nflreadr.nflverse.com/reference/load_schedules.html) is
updated whenever the underlying games file changes, which happens every
few minutes on game days. That’s why it doesn’t appear in the schedule
on the status page.

## nflverse Roster, Depth Chart and Injury Data

[Rosters](https://nflreadr.nflverse.com/reference/load_rosters.html),
[Depth Charts](https://nflverse.com/dictionary/#depth_charts) and
[Injuries](https://nflverse.com/dictionary/#injuries) are updated by the
same daily workflow. Rosters and depth charts update throughout the
year, injuries only during the season.

[Transactions](https://nflreadr.nflverse.com/reference/load_transactions.html)
are updated in the same runs. Every run rebuilds the whole current
season, so late corrections of the source are included.

Please note that the depth chart data source has changed after the 2024
season. From 2025 onwards, depth charts are not assigned a week.
Instead, each update provides a new ISO8601-formatted timestamp that
users can assign to any point in time during the season. Each update is
appended to the existing data with a new timestamp.

## Player Level Weekly NFL Next Gen Stats

Player level [weekly
stats](https://nflreadr.nflverse.com/reference/load_nextgen_stats.html)
provided by NFL Next Gen Stats update every night during the season. The
actual availability of new data depends on the update schedule of NGS.

## PFR Snap Counts and Advanced Stats

[Snap Count
data](https://nflreadr.nflverse.com/reference/load_snap_counts.html) and
[PFR Advanced
Stats](https://nflreadr.nflverse.com/reference/load_pfr_advstats.html)
update several times a day during the season and in the first half of
February. The actual availability of new data depends on the update
schedule of PFR.
