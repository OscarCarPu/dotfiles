s.options.memSize = 8192 * 16;
s.options.numBuffers = 1024 * 16;
s.waitForBoot {
    ~dirt = SuperDirt(2, s);
    ~dirt.loadSoundFiles;
    ~dirt.loadSoundFiles("~/.config/nvim/tidal-samples/*".standardizePath);
    s.sync;
    ~dirt.start(57120, 0 ! 12);
};
