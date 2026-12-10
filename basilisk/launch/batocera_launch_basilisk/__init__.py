from __future__ import annotations

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_launch import Command, Emulator, HotkeysContext

_LAUNCHER = '/userdata/system/add-ons/basilisk/launcher'


# batocera-launch emulator for Basilisk II (Batocera 44 and later, which have
# no configgen). The basilisk service links this package and its
# dist-info (the "basilisk" entry point) into Python's site-packages at
# boot. The launcher reads the ES options itself from batocera.conf.
@cached_dataclass
class BasiliskII(Emulator):

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        # Ctrl+Esc is Basilisk II's own quit key (Hotkey+Start)
        return {
            'name': 'basilisk',
            'keys': {'exit': ['KEY_LEFTCTRL', 'KEY_ESC']},
        }

    async def configure(self) -> Command:
        return Command([_LAUNCHER, str(self.rom)])
