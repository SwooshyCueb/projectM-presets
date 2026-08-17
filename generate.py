#!/usr/bin/env python3

import logging
import os
import shutil
import sys

from pathlib import Path
from tempfile import NamedTemporaryFile

TRACE   = logging.DEBUG - 5
MESSAGE = logging.INFO  + 2
STATUS  = logging.INFO  + 5

def trace(logger, msg, *args, **kwargs):
	logger.log(TRACE, msg, *args, **kwargs)

def message(logger, msg, *args, **kwargs):
	logger.log(MESSAGE, msg, *args, **kwargs)

def status(logger, msg, *args, **kwargs):
	logger.log(STATUS, msg, *args, **kwargs)

class LoggingColorFormatter(logging.Formatter):
	STYLE_RESET_OFFSET = 20
	ALL_RESET = 0

	STYLE_BRIGHT    = 1
	STYLE_DIM       = 2
	STYLE_BLINK     = 4
	STYLE_INVERT    = 7
	STYLE_HIDE      = 8

	STYLE_BRIGHT_RESET  = STYLE_RESET_OFFSET + STYLE_BRIGHT
	STYLE_DIM_RESET     = STYLE_RESET_OFFSET + STYLE_DIM
	STYLE_BLINK_RESET   = STYLE_RESET_OFFSET + STYLE_BLINK
	STYLE_INVERT_RESET  = STYLE_RESET_OFFSET + STYLE_INVERT
	STYLE_HIDE_RESET    = STYLE_RESET_OFFSET + STYLE_HIDE

	FG_COLOR_START      = 30
	BG_COLOR_START      = FG_COLOR_START + 10
	COLOR_ALT_OFFSET    = 60

	COLOR_IDX_RESET     = 9

	COLOR_IDX_BLACK     = 0
	COLOR_IDX_RED       = 1
	COLOR_IDX_GREEN     = 2
	COLOR_IDX_YELLOW    = 3
	COLOR_IDX_BLUE      = 4
	COLOR_IDX_MAGENTA   = 5
	COLOR_IDX_CYAN      = 6
	COLOR_IDX_LIGHTGRAY = 7

	COLOR_IDX_DARKGRAY      = COLOR_ALT_OFFSET + COLOR_IDX_BLACK
	COLOR_IDX_LIGHTRED      = COLOR_ALT_OFFSET + COLOR_IDX_RED
	COLOR_IDX_LIGHTGREEN    = COLOR_ALT_OFFSET + COLOR_IDX_GREEN
	COLOR_IDX_LIGHTYELLOW   = COLOR_ALT_OFFSET + COLOR_IDX_YELLOW
	COLOR_IDX_LIGHTBLUE     = COLOR_ALT_OFFSET + COLOR_IDX_BLUE
	COLOR_IDX_LIGHTMAGENTA  = COLOR_ALT_OFFSET + COLOR_IDX_MAGENTA
	COLOR_IDX_LIGHTCYAN     = COLOR_ALT_OFFSET + COLOR_IDX_CYAN
	COLOR_IDX_WHITE         = COLOR_ALT_OFFSET + COLOR_IDX_LIGHTGRAY

	FG_RESET = FG_COLOR_START + COLOR_IDX_RESET

	FG_BLACK        = FG_COLOR_START + COLOR_IDX_BLACK
	FG_RED          = FG_COLOR_START + COLOR_IDX_RED
	FG_GREEN        = FG_COLOR_START + COLOR_IDX_GREEN
	FG_YELLOW       = FG_COLOR_START + COLOR_IDX_YELLOW
	FG_BLUE         = FG_COLOR_START + COLOR_IDX_BLUE
	FG_MAGENTA      = FG_COLOR_START + COLOR_IDX_MAGENTA
	FG_CYAN         = FG_COLOR_START + COLOR_IDX_CYAN
	FG_LIGHTGRAY    = FG_COLOR_START + COLOR_IDX_LIGHTGRAY
	FG_DARKGRAY     = FG_COLOR_START + COLOR_IDX_DARKGRAY
	FG_LIGHTRED     = FG_COLOR_START + COLOR_IDX_LIGHTRED
	FG_LIGHTGREEN   = FG_COLOR_START + COLOR_IDX_LIGHTGREEN
	FG_LIGHTYELLOW  = FG_COLOR_START + COLOR_IDX_LIGHTYELLOW
	FG_LIGHTBLUE    = FG_COLOR_START + COLOR_IDX_LIGHTBLUE
	FG_LIGHTMAGENTA = FG_COLOR_START + COLOR_IDX_LIGHTMAGENTA
	FG_LIGHTCYAN    = FG_COLOR_START + COLOR_IDX_LIGHTCYAN
	FG_WHITE        = FG_COLOR_START + COLOR_IDX_WHITE

	BG_RESET = BG_COLOR_START + COLOR_IDX_RESET

	BG_BLACK        = BG_COLOR_START + COLOR_IDX_BLACK
	BG_RED          = BG_COLOR_START + COLOR_IDX_RED
	BG_GREEN        = BG_COLOR_START + COLOR_IDX_GREEN
	BG_YELLOW       = BG_COLOR_START + COLOR_IDX_YELLOW
	BG_BLUE         = BG_COLOR_START + COLOR_IDX_BLUE
	BG_MAGENTA      = BG_COLOR_START + COLOR_IDX_MAGENTA
	BG_CYAN         = BG_COLOR_START + COLOR_IDX_CYAN
	BG_LIGHTGRAY    = BG_COLOR_START + COLOR_IDX_LIGHTGRAY
	BG_DARKGRAY     = BG_COLOR_START + COLOR_IDX_DARKGRAY
	BG_LIGHTRED     = BG_COLOR_START + COLOR_IDX_LIGHTRED
	BG_LIGHTGREEN   = BG_COLOR_START + COLOR_IDX_LIGHTGREEN
	BG_LIGHTYELLOW  = BG_COLOR_START + COLOR_IDX_LIGHTYELLOW
	BG_LIGHTBLUE    = BG_COLOR_START + COLOR_IDX_LIGHTBLUE
	BG_LIGHTMAGENTA = BG_COLOR_START + COLOR_IDX_LIGHTMAGENTA
	BG_LIGHTCYAN    = BG_COLOR_START + COLOR_IDX_LIGHTCYAN
	BG_WHITE        = BG_COLOR_START + COLOR_IDX_WHITE

	@classmethod
	def get_sequence(cls, *args):
		if len(args) < 1:
			return None
		return '\033[' + ';'.join([str(arg) for arg in args]) + 'm'

	def __init__(self, *args, **kwargs):
		super().__init__(*args, **kwargs)
		self.enabled = sys.stdout.isatty()
		self.reset_all_seq = self.get_sequence(self.ALL_RESET)
		self.critical_seq = self.get_sequence(self.STYLE_BRIGHT, self.FG_LIGHTRED, self.BG_DARKGRAY)
		self.error_seq = self.get_sequence(self.STYLE_BRIGHT, self.FG_RED)
		self.warning_seq = self.get_sequence(self.STYLE_BRIGHT, self.FG_YELLOW)
		self.status_seq = self.get_sequence(self.STYLE_BRIGHT, self.FG_BLUE)
		self.message_seq = self.get_sequence(self.STYLE_BRIGHT, self.FG_LIGHTGRAY)

	def format(self, record):
		msg = super().format(record)

		if not self.enabled:
			return msg

		if record.levelno >= logging.CRITICAL:
			return self.critical_seq + msg + self.reset_all_seq
		elif record.levelno >= logging.ERROR:
			return self.error_seq + msg + self.reset_all_seq
		elif record.levelno >= logging.WARNING:
			return self.warning_seq + msg + self.reset_all_seq
		elif record.levelno >= STATUS:
			return self.status_seq + msg + self.reset_all_seq
		elif record.levelno >= MESSAGE:
			return self.message_seq + msg + self.reset_all_seq

		return msg

def init_logging(verbosity):
	log_level_offset = 0
	verbosity = verbosity + log_level_offset

	l = logging.getLogger()

	logging.addLevelName(STATUS, 'STATUS')
	logging.addLevelName(MESSAGE, 'MESSAGE')
	logging.addLevelName(TRACE, 'TRACE')

	l.setLevel(logging.NOTSET)

	formatter = LoggingColorFormatter()

	err_handler = logging.StreamHandler(sys.stderr)
	err_handler.setFormatter(formatter)

	info_handler = logging.StreamHandler(sys.stdout)
	info_handler.setFormatter(formatter)
	info_handler.addFilter(lambda rec: 1 if rec.levelno < logging.WARNING else 0)
	info_handler.setLevel(logging.CRITICAL)

	trace_handler = logging.StreamHandler(sys.stderr)
	trace_handler.setFormatter(formatter)
	trace_handler.addFilter(lambda rec: 1 if rec.levelno < logging.INFO else 0)
	trace_handler.setLevel(logging.CRITICAL)

	err_handler.setLevel(logging.ERROR)
	if verbosity >= -2:
		err_handler.setLevel(logging.WARNING)
	if verbosity == -1:
		info_handler.setLevel(STATUS)
	elif verbosity == 0:
		info_handler.setLevel(MESSAGE)
	elif verbosity >= 1:
		info_handler.setLevel(logging.INFO)
	if verbosity == 2:
		trace_handler.setLevel(logging.DEBUG)
	elif verbosity == 3:
		trace_handler.setLevel(TRACE)
	elif verbosity >= 4:
		trace_handler.setLevel(logging.NOTSET)
	if verbosity == 5:
		import multiprocessing.util as multiproc_util
		multiproc_util.log_to_stderr(logging.NOTSET)

	l.addHandler(err_handler)
	l.addHandler(info_handler)
	l.addHandler(trace_handler)

_custom_waveform_count = 4
_custom_shape_count = 4

def _write_section_header(section_name, preset_out_f):
	preset_out_f.write('[')
	preset_out_f.write(section_name)
	preset_out_f.write(']\n')

def _write_preset_section_header(section_empty, section_dir, preset_out_f):
	if section_empty:
		section_name = section_dir.name
		_write_section_header(section_name, preset_out_f)
	return False

def _write_sprite_section_header(section_empty, section_dir, preset_out_f):
	if section_empty:
		section_name = section_dir.name + '_BEGIN'
		_write_section_header(section_name, preset_out_f)
	return False

def _write_sprite_section_footer(section_dir, preset_out_f):
	section_name = section_dir.name + '_END'
	_write_section_header(section_name, preset_out_f)
	preset_out_f.write('\n')

def _write_preset_chunk(chunk_p, preset_out_f, line_prefix=None, number_lines=False, backticks=False):
	with chunk_p.open(mode='r', encoding='utf-8') as chunk_f:
		last_line = ''
		line_number = 0
		while True:
			chunk_line = chunk_f.readline()
			if chunk_line == '':
				if last_line != '' and last_line[-1] != '\n':
					preset_out_f.write('\n')
				break
			if line_prefix is not None:
				preset_out_f.write(line_prefix)
			if number_lines:
				line_number += 1
				preset_out_f.write(str(line_number))
				preset_out_f.write('=')
			if backticks:
				preset_out_f.write('`')
			preset_out_f.write(chunk_line)
			last_line = chunk_line

def write_preset_section(section_dir, preset_out_f):
	l = logging.getLogger(__name__)

	section_empty = True

	section_init_p = section_dir / 'init.ini'
	if section_init_p.is_file():
		section_empty = _write_preset_section_header(section_empty, section_dir, preset_out_f)
		_write_preset_chunk(section_init_p, preset_out_f)

	for wave_idx in range(0, _custom_waveform_count):
		wave_idx_s = str(wave_idx)

		wave_init_p = section_dir / ('wave' + wave_idx_s + '.init.ini')
		if wave_init_p.is_file():
			section_empty = _write_preset_section_header(section_empty, section_dir, preset_out_f)
			line_prefix = 'wavecode_' + wave_idx_s + '_'
			_write_preset_chunk(wave_init_p, preset_out_f, line_prefix=line_prefix)

		wave_init_eq_p = section_dir / ('wave' + wave_idx_s + '.init.eq')
		if wave_init_eq_p.is_file():
			section_empty = _write_preset_section_header(section_empty, section_dir, preset_out_f)
			line_prefix = 'wave_' + wave_idx_s + '_init'
			_write_preset_chunk(wave_init_eq_p, preset_out_f, line_prefix=line_prefix, number_lines=True)

		wave_per_frame_p = section_dir / ('wave' + wave_idx_s + '.per_frame.eq')
		if wave_per_frame_p.is_file():
			section_empty = _write_preset_section_header(section_empty, section_dir, preset_out_f)
			line_prefix = 'wave_' + wave_idx_s + '_per_frame'
			_write_preset_chunk(wave_per_frame_p, preset_out_f, line_prefix=line_prefix, number_lines=True)

		wave_per_point_p = section_dir / ('wave' + wave_idx_s + '.per_point.eq')
		if wave_per_point_p.is_file():
			section_empty = _write_preset_section_header(section_empty, section_dir, preset_out_f)
			line_prefix = 'wave_' + wave_idx_s + '_per_point'
			_write_preset_chunk(wave_per_point_p, preset_out_f, line_prefix=line_prefix, number_lines=True)

	for shape_idx in range(0, _custom_shape_count):
		shape_idx_s = str(shape_idx)

		shape_init_p = section_dir / ('shape' + shape_idx_s + '.init.ini')
		if shape_init_p.is_file():
			section_empty = _write_preset_section_header(section_empty, section_dir, preset_out_f)
			line_prefix = 'shapecode_' + shape_idx_s + '_'
			_write_preset_chunk(shape_init_p, preset_out_f, line_prefix=line_prefix)

		shape_init_eq_p = section_dir / ('shape' + shape_idx_s + '.init.eq')
		if shape_init_eq_p.is_file():
			section_empty = _write_preset_section_header(section_empty, section_dir, preset_out_f)
			line_prefix = 'shape_' + shape_idx_s + '_init'
			_write_preset_chunk(shape_init_eq_p, preset_out_f, line_prefix=line_prefix, number_lines=True)

		shape_per_frame_p = section_dir / ('shape' + shape_idx_s + '.per_frame.eq')
		if shape_per_frame_p.is_file():
			section_empty = _write_preset_section_header(section_empty, section_dir, preset_out_f)
			line_prefix = 'shape_' + shape_idx_s + '_per_frame'
			_write_preset_chunk(shape_per_frame_p, preset_out_f, line_prefix=line_prefix, number_lines=True)

	section_per_frame_init_p = section_dir / 'per_frame_init.eq'
	if section_per_frame_init_p.is_file():
		section_empty = _write_preset_section_header(section_empty, section_dir, preset_out_f)
		_write_preset_chunk(section_per_frame_init_p, preset_out_f, line_prefix='per_frame_init_', number_lines=True)

	section_per_frame_p = section_dir / 'per_frame.eq'
	if section_per_frame_p.is_file():
		section_empty = _write_preset_section_header(section_empty, section_dir, preset_out_f)
		_write_preset_chunk(section_per_frame_p, preset_out_f, line_prefix='per_frame_', number_lines=True)

	section_per_pixel_p = section_dir / 'per_pixel.eq'
	if section_per_pixel_p.is_file():
		section_empty = _write_preset_section_header(section_empty, section_dir, preset_out_f)
		_write_preset_chunk(section_per_pixel_p, preset_out_f, line_prefix='per_pixel_', number_lines=True)

	section_warp_p = section_dir / 'warp.fx'
	if section_warp_p.is_file():
		section_empty = _write_preset_section_header(section_empty, section_dir, preset_out_f)
		_write_preset_chunk(section_warp_p, preset_out_f, line_prefix='warp_', number_lines=True, backticks=True)

	section_comp_p = section_dir / 'comp.fx'
	if section_comp_p.is_file():
		section_empty = _write_preset_section_header(section_empty, section_dir, preset_out_f)
		_write_preset_chunk(section_comp_p, preset_out_f, line_prefix='comp_', number_lines=True, backticks=True)

	if not section_empty:
		preset_out_f.write('\n')
		return True
	return False

def write_sprite_section(section_dir, preset_out_f):
	l = logging.getLogger(__name__)

	section_empty = True

	section_init_p = section_dir / 'init.ini'
	if section_init_p.is_file():
		section_empty = _write_sprite_section_header(section_empty, section_dir, preset_out_f)
		_write_preset_chunk(section_init_p, preset_out_f)

	section_code_p = section_dir / 'code.eq'
	if section_code_p.is_file():
		section_empty = _write_sprite_section_header(section_empty, section_dir, preset_out_f)
		_write_preset_chunk(section_code_p, preset_out_f, line_prefix='code_', number_lines=True)

	if not section_empty:
		_write_sprite_section_footer(section_dir, preset_out_f)
		return True
	return False

def generate_preset(preset_src_dir, wd):
	l = logging.getLogger(__name__)

	preset_name = preset_src_dir.name
	preset_fname = preset_name + '.milk'

	status(l, 'Generating preset \'%s\'', preset_name)

	preset_dist_dir = wd / 'dist' / preset_name
	preset_out_dir = preset_dist_dir / 'presets'
	texture_out_dir = preset_dist_dir / 'textures'

	all_presets_out_dir = wd / 'presets'
	all_textures_out_dir = wd / 'textures'

	textures_src_dir = preset_src_dir / 'textures'

	preset_empty = True
	with NamedTemporaryFile(mode='w', encoding='utf-8', newline='\r\n', suffix='.milk', delete=False) as preset_out_f:
		try:
			preset_init_p = preset_src_dir / 'init.ini'
			if preset_init_p.is_file():
				_write_preset_chunk(preset_init_p, preset_out_f)

			section_dir = preset_src_dir / 'preset00'
			if preset_src_dir.is_dir() and write_preset_section(section_dir, preset_out_f):
				preset_empty = False

			sprite_dir = preset_src_dir / 'SPRITE1'
			if sprite_dir.is_dir() and write_sprite_section(sprite_dir, preset_out_f):
				preset_empty = False

		except Exception as e:
			preset_out_f.close()
			os.unlink(preset_out_f.name)
			raise

	if preset_empty:
		os.unlink(preset_out_f.name)
	else:
		preset_out_ptmp = Path(preset_out_f.name)

		preset_out_dir.mkdir(parents=True, exist_ok=True)
		all_presets_out_dir.mkdir(parents=True, exist_ok=True)

		preset_dist_out = preset_out_dir / preset_fname
		try:
			preset_out_ptmp.replace(preset_dist_out)
		except Exception:
			shutil.move(preset_out_ptmp, preset_dist_out)
		preset_dist_out.copy(all_presets_out_dir / preset_fname)

		if textures_src_dir.is_dir():
			texture_out_dir.mkdir(parents=True, exist_ok=True)
			all_textures_out_dir.mkdir(parents=True, exist_ok=True)
			for texture_src_path in textures_src_dir.iterdir():
				if texture_src_path.is_file():
					texture_src_path.copy(texture_out_dir / texture_src_path.name)
					texture_src_path.copy(all_textures_out_dir / texture_src_path.name)

	return not preset_empty

def main():
	l = logging.getLogger(__name__)

	init_logging(1)

	try:
		_script_dir = Path(__file__).parent.resolve(strict=True)
		os.chdir(_script_dir)
	except OSError:
		pass

	cwd = Path.cwd()
	presets_src_dir = cwd / 'src'

	preset_qty = 0
	generated_qty = 0

	for preset_src_dir in presets_src_dir.iterdir():
		if not preset_src_dir.is_dir():
			continue
		preset_name = preset_src_dir.name
		generated = generate_preset(preset_src_dir, cwd)
		preset_qty += 1
		if generated:
			generated_qty += 1
		else:
			l.info('No preset content. Skipping.')

	status(l, 'Done!')
	l.info('Processed %d presets.', preset_qty)
	l.info('Generated %d presets.', generated_qty)

	return 0

if __name__ == '__main__':
	sys.exit(main())
