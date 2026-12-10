from __future__ import annotations

from typing import TYPE_CHECKING

from ... import Command
from ..Generator import Generator

if TYPE_CHECKING:
    from ...types import HotkeysContext

_LAUNCHER = '/userdata/system/add-ons/basilisk/launcher'

# es_features options passed to the launcher as BASILISK_<NAME> (system,
# per-game and global settings already merged by configgen).
_OPTIONS = (
    'basilisk_ram',
    'basilisk_resolution',
    'basilisk_jit',
    'basilisk_sound',
    'basilisk_idlewait',
    'basilisk_integer_scale',
    'basilisk_cdboot',
    'basilisk_colors',
    'basilisk_model',
)


# configgen generator for Basilisk II (Batocera 40-43). The basilisk
# service links this folder into configgen/generators at boot.
class BasiliskGenerator(Generator):

    def getHotkeysContext(self) -> HotkeysContext:
        # Ctrl+Esc is Basilisk II's own quit key (Hotkey+Start)
        return {
            "name": "basilisk",
            "keys": {"exit": ["KEY_LEFTCTRL", "KEY_ESC"]}
        }

    def getMouseMode(self, config, rom):
        return True

    def generate(self, system, rom, playersControllers, metadata, guns, wheels, gameResolution):
        env = {}
        for option in _OPTIONS:
            value = system.config.get(option)
            if value not in (None, ''):
                env['BASILISK_' + option[len('basilisk_'):].upper()] = str(value)
        try:
            env['BASILISK_SCREEN'] = f"{gameResolution['width']}x{gameResolution['height']}"
        except (KeyError, TypeError):
            pass

        return Command.Command(array=[_LAUNCHER, str(rom)], env=env)


# Name used by some configgen versions
BasiliskIIGenerator = BasiliskGenerator
