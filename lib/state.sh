#!/bin/sh

[ -n "${GPU_REVAMPED_STATE_LOADED:-}" ] && return 0
GPU_REVAMPED_STATE_LOADED=1

GPU_REVAMPED_SETTINGS='popup_key	M-g
popup_width	80%
popup_height	80%
popup_command
interval	5
detail_interval	60
history_size	20
render	jobs
medium	gpu_percentage gpu_icon gpu_fg_color gpu_bg_color gpu_temp gpu_temp_icon gpu_temp_fg_color gpu_temp_bg_color gram_percentage gram_icon gram_fg_color gram_bg_color
compact	gpu_percentage gpu_icon gpu_fg_color gpu_bg_color gpu_temp_fg_color gpu_temp_bg_color gram_fg_color gram_bg_color
medium_thresh	30
high_thresh	80
temp_medium_thresh	65
temp_high_thresh	80
gram_medium_thresh	50
gram_high_thresh	85
low_icon	▰▱▱
medium_icon	▰▰▱
high_icon	▰▰▰
temp_low_icon
temp_medium_icon
temp_high_icon
gram_low_icon	▰▱▱
gram_medium_icon	▰▰▱
gram_high_icon	▰▰▰
low_fg_color
medium_fg_color
high_fg_color
low_bg_color
medium_bg_color
high_bg_color
temp_low_fg_color
temp_medium_fg_color
temp_high_fg_color
temp_low_bg_color
temp_medium_bg_color
temp_high_bg_color
gram_low_fg_color
gram_medium_fg_color
gram_high_fg_color
gram_low_bg_color
gram_medium_bg_color
gram_high_bg_color
temp_unit	C
percentage_format	%s%%
temp_format
freq_format	%sMHz
power_format	%sW
power_pct_format	%s%%
fan_format	%s%%
enc_format	%s%%
dec_format	%s%%
throttle_format	%s
pstate_format	%s
top_process_format	%s
gram_format	%s%%
gram_abs_format	%s / %s
icons	ascii
fixed_width	off
percentage_label
temp_label
freq_label
graph_label
power_label
power_pct_label
fan_label
enc_label
dec_label
throttle_label
pstate_label
top_process_label
gram_percentage_label
gram_used_label
percentage_width
temp_width
freq_width
graph_width
power_width
power_pct_width
fan_width
enc_width
dec_width
throttle_width
pstate_width
top_process_width
gram_percentage_width
gram_used_width
notify	0'
GPU_REVAMPED_NAMES='popup_key popup_width popup_height popup_command interval detail_interval history_size render medium compact medium_thresh high_thresh temp_medium_thresh temp_high_thresh gram_medium_thresh gram_high_thresh low_icon medium_icon high_icon temp_low_icon temp_medium_icon temp_high_icon gram_low_icon gram_medium_icon gram_high_icon low_fg_color medium_fg_color high_fg_color low_bg_color medium_bg_color high_bg_color temp_low_fg_color temp_medium_fg_color temp_high_fg_color temp_low_bg_color temp_medium_bg_color temp_high_bg_color gram_low_fg_color gram_medium_fg_color gram_high_fg_color gram_low_bg_color gram_medium_bg_color gram_high_bg_color temp_unit percentage_format temp_format freq_format power_format power_pct_format fan_format enc_format dec_format throttle_format pstate_format top_process_format gram_format gram_abs_format icons fixed_width percentage_label temp_label freq_label graph_label power_label power_pct_label fan_label enc_label dec_label throttle_label pstate_label top_process_label gram_percentage_label gram_used_label percentage_width temp_width freq_width graph_width power_width power_pct_width fan_width enc_width dec_width throttle_width pstate_width top_process_width gram_percentage_width gram_used_width notify'
GPU_REVAMPED_CARRIED='popup_width popup_height popup_command interval detail_interval history_size render medium_thresh high_thresh temp_medium_thresh temp_high_thresh gram_medium_thresh gram_high_thresh low_icon medium_icon high_icon temp_low_icon temp_medium_icon temp_high_icon gram_low_icon gram_medium_icon gram_high_icon low_fg_color medium_fg_color high_fg_color low_bg_color medium_bg_color high_bg_color temp_low_fg_color temp_medium_fg_color temp_high_fg_color temp_low_bg_color temp_medium_bg_color temp_high_bg_color gram_low_fg_color gram_medium_fg_color gram_high_fg_color gram_low_bg_color gram_medium_bg_color gram_high_bg_color temp_unit percentage_format temp_format freq_format power_format power_pct_format fan_format enc_format dec_format throttle_format pstate_format top_process_format gram_format gram_abs_format icons fixed_width percentage_label temp_label freq_label graph_label power_label power_pct_label fan_label enc_label dec_label throttle_label pstate_label top_process_label gram_percentage_label gram_used_label percentage_width temp_width freq_width graph_width power_width power_pct_width fan_width enc_width dec_width throttle_width pstate_width top_process_width gram_percentage_width gram_used_width notify'
GPU_REVAMPED_LIVE='util util_ts util_lock util_lock_ts util_history temp temp_ts freq freq_ts gram gram_used gram_total power power_pct power_ts fan fan_ts enc dec codec_ts throttle throttle_ts pstate pstate_ts top_process top_process_ts notified published'
GPU_REVAMPED_S_popup_key='M-g'
GPU_REVAMPED_S_popup_width='80%'
GPU_REVAMPED_S_popup_height='80%'
GPU_REVAMPED_S_popup_command=''
GPU_REVAMPED_S_interval='5'
GPU_REVAMPED_S_detail_interval='60'
GPU_REVAMPED_S_history_size='20'
GPU_REVAMPED_S_render='jobs'
GPU_REVAMPED_S_medium='gpu_percentage gpu_icon gpu_fg_color gpu_bg_color gpu_temp gpu_temp_icon gpu_temp_fg_color gpu_temp_bg_color gram_percentage gram_icon gram_fg_color gram_bg_color'
GPU_REVAMPED_S_compact='gpu_percentage gpu_icon gpu_fg_color gpu_bg_color gpu_temp_fg_color gpu_temp_bg_color gram_fg_color gram_bg_color'
GPU_REVAMPED_S_breakpoints=''
GPU_REVAMPED_S_medium_thresh='30'
GPU_REVAMPED_S_high_thresh='80'
GPU_REVAMPED_S_temp_medium_thresh='65'
GPU_REVAMPED_S_temp_high_thresh='80'
GPU_REVAMPED_S_gram_medium_thresh='50'
GPU_REVAMPED_S_gram_high_thresh='85'
GPU_REVAMPED_S_low_icon='▰▱▱'
GPU_REVAMPED_S_medium_icon='▰▰▱'
GPU_REVAMPED_S_high_icon='▰▰▰'
GPU_REVAMPED_S_temp_low_icon=''
GPU_REVAMPED_S_temp_medium_icon=''
GPU_REVAMPED_S_temp_high_icon=''
GPU_REVAMPED_S_gram_low_icon='▰▱▱'
GPU_REVAMPED_S_gram_medium_icon='▰▰▱'
GPU_REVAMPED_S_gram_high_icon='▰▰▰'
GPU_REVAMPED_S_low_fg_color=''
GPU_REVAMPED_S_medium_fg_color=''
GPU_REVAMPED_S_high_fg_color=''
GPU_REVAMPED_S_low_bg_color=''
GPU_REVAMPED_S_medium_bg_color=''
GPU_REVAMPED_S_high_bg_color=''
GPU_REVAMPED_S_temp_low_fg_color=''
GPU_REVAMPED_S_temp_medium_fg_color=''
GPU_REVAMPED_S_temp_high_fg_color=''
GPU_REVAMPED_S_temp_low_bg_color=''
GPU_REVAMPED_S_temp_medium_bg_color=''
GPU_REVAMPED_S_temp_high_bg_color=''
GPU_REVAMPED_S_gram_low_fg_color=''
GPU_REVAMPED_S_gram_medium_fg_color=''
GPU_REVAMPED_S_gram_high_fg_color=''
GPU_REVAMPED_S_gram_low_bg_color=''
GPU_REVAMPED_S_gram_medium_bg_color=''
GPU_REVAMPED_S_gram_high_bg_color=''
GPU_REVAMPED_S_temp_unit='C'
GPU_REVAMPED_S_percentage_format='%s%%'
GPU_REVAMPED_S_temp_format=''
GPU_REVAMPED_S_freq_format='%sMHz'
GPU_REVAMPED_S_power_format='%sW'
GPU_REVAMPED_S_power_pct_format='%s%%'
GPU_REVAMPED_S_fan_format='%s%%'
GPU_REVAMPED_S_enc_format='%s%%'
GPU_REVAMPED_S_dec_format='%s%%'
GPU_REVAMPED_S_throttle_format='%s'
GPU_REVAMPED_S_pstate_format='%s'
GPU_REVAMPED_S_top_process_format='%s'
GPU_REVAMPED_S_gram_format='%s%%'
GPU_REVAMPED_S_gram_abs_format='%s / %s'
GPU_REVAMPED_S_icons='ascii'
GPU_REVAMPED_S_fixed_width='off'
GPU_REVAMPED_S_percentage_label=''
GPU_REVAMPED_S_temp_label=''
GPU_REVAMPED_S_freq_label=''
GPU_REVAMPED_S_graph_label=''
GPU_REVAMPED_S_power_label=''
GPU_REVAMPED_S_power_pct_label=''
GPU_REVAMPED_S_fan_label=''
GPU_REVAMPED_S_enc_label=''
GPU_REVAMPED_S_dec_label=''
GPU_REVAMPED_S_throttle_label=''
GPU_REVAMPED_S_pstate_label=''
GPU_REVAMPED_S_top_process_label=''
GPU_REVAMPED_S_gram_percentage_label=''
GPU_REVAMPED_S_gram_used_label=''
GPU_REVAMPED_S_percentage_width=''
GPU_REVAMPED_S_temp_width=''
GPU_REVAMPED_S_freq_width=''
GPU_REVAMPED_S_graph_width=''
GPU_REVAMPED_S_power_width=''
GPU_REVAMPED_S_power_pct_width=''
GPU_REVAMPED_S_fan_width=''
GPU_REVAMPED_S_enc_width=''
GPU_REVAMPED_S_dec_width=''
GPU_REVAMPED_S_throttle_width=''
GPU_REVAMPED_S_pstate_width=''
GPU_REVAMPED_S_top_process_width=''
GPU_REVAMPED_S_gram_percentage_width=''
GPU_REVAMPED_S_gram_used_width=''
GPU_REVAMPED_S_notify='0'
GPU_REVAMPED_S_util=''
GPU_REVAMPED_S_util_ts=''
GPU_REVAMPED_S_util_lock=''
GPU_REVAMPED_S_util_lock_ts=''
GPU_REVAMPED_S_util_history=''
GPU_REVAMPED_S_temp=''
GPU_REVAMPED_S_temp_ts=''
GPU_REVAMPED_S_freq=''
GPU_REVAMPED_S_freq_ts=''
GPU_REVAMPED_S_gram=''
GPU_REVAMPED_S_gram_used=''
GPU_REVAMPED_S_gram_total=''
GPU_REVAMPED_S_power=''
GPU_REVAMPED_S_power_pct=''
GPU_REVAMPED_S_power_ts=''
GPU_REVAMPED_S_fan=''
GPU_REVAMPED_S_fan_ts=''
GPU_REVAMPED_S_enc=''
GPU_REVAMPED_S_dec=''
GPU_REVAMPED_S_codec_ts=''
GPU_REVAMPED_S_throttle=''
GPU_REVAMPED_S_throttle_ts=''
GPU_REVAMPED_S_pstate=''
GPU_REVAMPED_S_pstate_ts=''
GPU_REVAMPED_S_top_process=''
GPU_REVAMPED_S_top_process_ts=''
GPU_REVAMPED_S_notified=''
GPU_REVAMPED_S_published=''
GPU_REVAMPED_METRICS='gpu_percentage gpu_icon gpu_fg_color gpu_bg_color gpu_graph gpu_temp gpu_temp_icon gpu_temp_fg_color gpu_temp_bg_color gpu_freq gpu_power gpu_power_pct gpu_fan gpu_enc gpu_dec gpu_throttle gpu_pstate gpu_top_process gram_percentage gram_icon gram_fg_color gram_bg_color gram_used'
GPU_REVAMPED_LABELLED='percentage temp freq graph power power_pct fan enc dec throttle pstate top_process gram_percentage gram_used'
GPU_REVAMPED_SHORT='gpu_percentage gpu_temp gpu_freq gpu_graph gpu_power gpu_power_pct gpu_fan gpu_enc gpu_dec gpu_throttle gpu_pstate gpu_top_process gram_percentage gram_used'
GPU_REVAMPED_FORM=full
GPU_REVAMPED_COMPACT_GRAPH=5
GPU_REVAMPED_COMPACT_PROCESS=8
GPU_REVAMPED_COMPACT_REASON=4
GPU_REVAMPED_TRIM=''
GPU_REVAMPED_DEFAULT_POPUP_KEY='M-g'
GPU_REVAMPED_DEFAULT_INTERVAL=5
GPU_REVAMPED_DEFAULT_DETAIL=60
GPU_REVAMPED_DEFAULT_HISTORY=20
GPU_REVAMPED_DEFAULT_MEDIUM=30
GPU_REVAMPED_DEFAULT_HIGH=80
GPU_REVAMPED_DEFAULT_TEMP_MEDIUM=65
GPU_REVAMPED_DEFAULT_TEMP_HIGH=80
GPU_REVAMPED_DEFAULT_GRAM_MEDIUM=50
GPU_REVAMPED_DEFAULT_GRAM_HIGH=85
GPU_REVAMPED_POPUP_SINCE=3.2
GPU_REVAMPED_NOTES_SINCE=3.1
GPU_REVAMPED_SYS="${REVAMPED_TEST_SYS:-/sys}"
GPU_REVAMPED_EMPTY='gpu-revamped-empty-argument'
GPU_REVAMPED_TMUX=''
GPU_REVAMPED_NOTES=0
GPU_REVAMPED_TOOL=''
GPU_REVAMPED_JOB=''
GPU_REVAMPED_KEYS=''
GPU_REVAMPED_SKIPPED=''
GPU_REVAMPED_PLAN=''
GPU_REVAMPED_NOW=0
GPU_REVAMPED_LIMIT=5
GPU_REVAMPED_DETAIL=60
GPU_REVAMPED_NUMBER=0
GPU_REVAMPED_DOUBLED=''
GPU_REVAMPED_WANT=''
GPU_REVAMPED_DUE=''
GPU_REVAMPED_LINE=''
GPU_REVAMPED_POPUP_OK=0
GPU_REVAMPED_STORED=0
GPU_REVAMPED_TIER='low'
GPU_REVAMPED_OUT=''
GPU_REVAMPED_LABEL=''
GPU_REVAMPED_WIDTH=''
GPU_REVAMPED_GLYPH=''
GPU_REVAMPED_NATURAL=0
GPU_REVAMPED_MONITOR=''
GPU_REVAMPED_CARD=''
GPU_REVAMPED_IOREG=''
GPU_REVAMPED_PAIR=''
GPU_REVAMPED_TEXT=''
GPU_REVAMPED_HISTORY=''
GPU_REVAMPED_A=''
GPU_REVAMPED_B=''
GPU_REVAMPED_F_util=''
GPU_REVAMPED_F_temp=''
GPU_REVAMPED_F_freq=''
GPU_REVAMPED_F_gram=''
GPU_REVAMPED_F_gram_used=''
GPU_REVAMPED_F_gram_total=''
GPU_REVAMPED_F_power=''
GPU_REVAMPED_F_power_pct=''
GPU_REVAMPED_F_fan=''
GPU_REVAMPED_F_enc=''
GPU_REVAMPED_F_dec=''
GPU_REVAMPED_F_throttle=''
GPU_REVAMPED_F_pstate=''
GPU_REVAMPED_F_top_process=''
REVAMPED_CACHE_PREFIX=gpu_revamped
GPU_REVAMPED_KINDS='interval	number
detail_interval	number
history_size	number
medium_thresh	number
high_thresh	number
temp_medium_thresh	number
temp_high_thresh	number
gram_medium_thresh	number
gram_high_thresh	number
percentage_width	number
temp_width	number
freq_width	number
graph_width	number
power_width	number
power_pct_width	number
fan_width	number
enc_width	number
dec_width	number
throttle_width	number
pstate_width	number
top_process_width	number
gram_percentage_width	number
gram_used_width	number
render	jobs options
icons	ascii nerd
fixed_width	on off
temp_unit	C F
notify	0 1'
