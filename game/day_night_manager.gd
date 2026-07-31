extends Node

## DayAndNightCycleManager (autoload "DayNightCycle"): the single source of
## game time. Emits time_tick per game minute, time_tick_day at midnight,
## season_changed every DAYS_PER_SEASON days. The game scene drives its
## CanvasModulate color from day_fraction(); crops listen to time_tick_day.
## The story opens in winter, so the season cycle starts there.

signal time_tick(day, hour, minute)
signal time_tick_day(day)
signal season_changed(season)

const MINUTES_PER_DAY = 1440
const DAYS_PER_SEASON = 7
const SEASONS = ["winter", "spring", "summer", "fall"]

var game_minutes_per_real_second = 10.0
var total_minutes = 8.0 * 60.0
var day = 0
var season_index = 0

var _last_emitted_minute = -1

func _process(delta):
	advance_minutes(delta * game_minutes_per_real_second)

## Public so tests and sleep/festival mechanics can jump time.
func advance_minutes(minutes):
	total_minutes += minutes
	while total_minutes >= MINUTES_PER_DAY:
		total_minutes -= MINUTES_PER_DAY
		day += 1
		time_tick_day.emit(day)
		if day % DAYS_PER_SEASON == 0:
			season_index = (season_index + 1) % SEASONS.size()
			season_changed.emit(SEASONS[season_index])
	var minute_of_day = int(total_minutes)
	if minute_of_day != _last_emitted_minute:
		_last_emitted_minute = minute_of_day
		@warning_ignore("integer_division")
		time_tick.emit(day, minute_of_day / 60, minute_of_day % 60)

func day_fraction():
	return total_minutes / float(MINUTES_PER_DAY)

func season():
	return SEASONS[season_index]
