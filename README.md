## Tetriz

I've been wanting to learn about [raylib](https://www.raylib.com/) for a long time, so after watching [Brad Cyper's Zig Invaders](https://github.com/bradcypert/zig-invaders) on YouTube, I wanted to try to do something similar on my own and Tetris was a natural choice since I spent many hours playing it in the 90's. The whole process was a lot of fun and this is the result:

![Tetriz](images/tetriz-game.png)

Although one could link with `raylib` directly, using the [Zig bindings](https://github.com/raylib-zig/raylib-zig) felt more idiomatic. Unfortunately I soon learned that `raylib` is quite a big library and this little game barely scratched its surface. So much more to learn in future projects!

Assuming you have Zig installed:

```
 % git clone git@github.com:sigfpe8/tetriz.git
   ...
% cd tetriz
tetriz % zig build run
```

Tested on macOS 26.5 (Tahoe) with Zig 0.16.0.

To play:

![Help](images/tetriz-help.png)


