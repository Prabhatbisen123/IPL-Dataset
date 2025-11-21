-- IPL Dataset
Select top 10 * from Deliveries;
Select top 10 * from Matches;

/*
Select * from Deliveries where match_id = '335982' and inning = '1'
Select batter, sum(batsman_runs) as RunsScored from Deliveries where match_id = '335982' and batting_team in 
('Kolkata Knight Riders', 'Royal Challengers Bangalore')
group by batter
order by RunsScored

Select bowler, sum(extra_runs) from Deliveries where match_id = '335982' and inning = '1'
group by bowler

Select * from Matches
inner join Deliveries
	On Matches.id = Deliveries.match_id
*/


-- Season Analysis - 2024

-- Total league state wins
Select winner, Count(winner) from Matches where season = '2024' and match_type = 'League'
Group by winner

-- Highest Run scorer 
Select batter, sum(Deliveries.batsman_runs) as RunScored from Deliveries
join Matches
	on Deliveries.match_id = Matches.id
where Matches.season = '2024'
group by batter
order by RunScored DESC

-- Another way using subquery
Select batter, sum(batsman_runs) from Deliveries
where match_id in (select id from Matches where season = '2024')
group by batter
order by 2 desc

-- Highest Strike Rate with runs scored and balls played
With CTE_Strike_Rate AS
(
Select batter, sum(Deliveries.batsman_runs) as runs_scored, COUNT(Deliveries.batsman_runs) AS balls_played from Deliveries
join Matches
	On Deliveries.match_id = Matches.id
Where Matches.season = '2024' and (Deliveries.extras_type is NULL or (Deliveries.extras_type not in ('wides')))
group by Deliveries.batter
)
Select top 20 batter, runs_scored, balls_played, Round(runs_scored / balls_played, 4)*100 as strike_rate from CTE_Strike_Rate
where balls_played > 200
order by 4 desc

-- Number of boundaries (4s)
Select batter, COUNT(batsman_runs) as Fours from Deliveries
join Matches
	On Deliveries.match_id = Matches.id
Where Matches.season = '2024' and Deliveries.batsman_runs = '4'
group by Deliveries.batter
order by 2 Desc

-- Number of boundaries (6s)
Select batter, COUNT(batsman_runs) as Fours from Deliveries
join Matches
	On Deliveries.match_id = Matches.id
Where Matches.season = '2024' and Deliveries.batsman_runs = '6'
group by Deliveries.batter
order by 2 Desc

-- Number of times batter was out
Select player_dismissed, COUNT(player_dismissed) as Wicket from Deliveries
join Matches
	On Deliveries.match_id = Matches.id
Where Matches.season = '2024' and player_dismissed <> 'NA'
group by Deliveries.player_dismissed
order by 2 desc

-- Batting average of all batters
With Runs As 
(
Select batter as player, sum(Deliveries.batsman_runs) as runs_scored from Deliveries
Join Matches
    On Deliveries.match_id = Matches.id
Where Matches.season = '2024'
Group by batter
),

Outs As
(
Select player_dismissed as player, COUNT(Deliveries.player_dismissed) as dismissals from Deliveries
Join Matches
    On Deliveries.match_id = Matches.id
Where Matches.season = '2024' and player_dismissed <> 'NA'
Group by Deliveries.player_dismissed
)
Select r.player, r.runs_scored, o.dismissals, Round(r.runs_scored/o.dismissals, 2) as batting_average from Runs r
Join Outs o
    On r.player = o.player
Order by 3 desc

-- This leaves out the batter with zero dismissals.
With Runs As 
(
Select batter as player, sum(Deliveries.batsman_runs) as runs_scored from Deliveries
Join Matches
    On Deliveries.match_id = Matches.id
Where Matches.season = '2024'
Group by batter
),

Outs As
(
Select player_dismissed as player, COUNT(Deliveries.player_dismissed) as dismissals from Deliveries
Join Matches
    On Deliveries.match_id = Matches.id
Where Matches.season = '2024' and player_dismissed <> 'NA'
Group by Deliveries.player_dismissed
)
Select 
    Coalesce(r.player, o.player) as player,
    Coalesce(r.runs_scored, 0) as runs_scored,
    Coalesce(o.dismissals, 0) as dismissals,
    Case
        When Coalesce(o.dismissals, 0) = 0 then null
        Else Round(Coalesce(r.runs_scored, 0)*1.0/ o.dismissals, 2) 
    End as batting_average 
From Runs r
Full outer Join Outs o
    On r.player = o.player
Order by 3 desc

-- Highest score of Individual players
Select 
    d.batter, SUM(d.batsman_runs)
From Deliveries d
Join Matches m
    On d.match_id = m.id
Where m.season = '2024'
Group by d.batter
Order by 2 desc

Select 
    batter, Max(runs_scored) as highest_score
From
    (
    Select 
        d.match_id, d.batter, SUM(d.batsman_runs) as runs_scored
    From Deliveries d
    Join Matches m
        On d.match_id = m.id
    Where m.season = '2024'
    Group by d.batter, d.match_id
    ) As innings_score
Group by batter
Order by 2 desc

-- Number of hundreds scored by a batsmen
Select
    batter, COUNT(runs_scored)
From 
    (
    Select 
        d.match_id, d.batter, SUM(d.batsman_runs) as runs_scored
    From Deliveries d
    Join Matches m
        On d.match_id = m.id
    Where m.season = '2024'
    Group by d.batter, d.match_id
    ) As innings_score
Where runs_scored >= '100'
Group by batter
Order by 2 desc

-- Number of fifty scored by a batsman
Select
    batter, COUNT(runs_scored)
From 
    (
    Select 
        d.match_id, d.batter, SUM(d.batsman_runs) as runs_scored
    From Deliveries d
    Join Matches m
        On d.match_id = m.id
    Where m.season = '2024'
    Group by d.batter, d.match_id
    ) As innings_score
Where runs_scored >= '50' and runs_scored < '100'
Group by batter
Order by 2 desc


-- Number of dot balls faced by a batsman
Select 
    d.batter as batter, COUNT(d.batsman_runs) as dots
From Deliveries d
Join Matches m
    On d.match_id = m.id
Where m.season = '2024' and d.batsman_runs='0' and (d.extras_type is NULL or (d.extras_type not in ('wides')))
Group by d.batter
Order by 2 desc



/*
-- Temp Table 
drop table if exists #temp_Average
Create table #temp_Average
(
batter varchar(100),
runs_scored int,
balls_played int,
outs int
)

Insert into #temp_Average (batter, runs_scored, balls_played)
Select d.batter, SUM(d.batsman_runs), COUNT(d.batsman_runs) from Deliveries d
join Matches m
	on d.match_id = m.id
where m.season = '2024' and (d.extras_type is NULL or (d.extras_type not in ('wides')))
Group by d.batter

Insert into #temp_Average (outs)
Select COUNT(player_dismissed) from Deliveries
join Matches
	On Deliveries.match_id = Matches.id
Where Matches.season = '2024' and player_dismissed <> 'NA'
group by Deliveries.player_dismissed

Select * from #temp_Average
drop table #temp_Average
*/

/*
Select bowler, (count(Deliveries.batsman_runs)/6) as Overs from Deliveries
join Matches
	on Deliveries.match_id = Matches.id
where Matches.season = '2024'
group by bowler
order by 2 DESC



CREATE TABLE #temp_batsman_performance 
(
SELECT
    batter,
    SUM(batsman_runs) AS runs_scored,
    COUNT(*) AS balls_played
FROM
    Deliveries
WHERE
    extras_type IS NULL OR extras_type NOT IN ('wides', 'noballs')
GROUP BY
    batter;
)
*/