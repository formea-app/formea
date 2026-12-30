library;

import 'sound_device.dart';
import 'sound_device_stub.dart'
    if (dart.library.io) 'sound_device_io.dart'
    as impl;

SoundDevice platformSoundDevice() => impl.createSoundDevice();
