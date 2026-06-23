const std = @import("std");
const rl = @import("raylib");
const Color = rl.Color;

const screenWidth = 800;
const screenHeight = 600;

// Main board
const blockSide = 25;
const nRows = 20;
const nCols = 10;
const maxRow = nRows - 1;
const maxCol = nCols - 1;
const boardWidth = blockSide * nCols;
const boardHeight = blockSide * nRows;
const boardX = (screenWidth - boardWidth) / 2 - 100;
const boardY = (screenHeight - boardHeight) / 2;
const coBoard = Color.dark_green;
const coLines = Color.beige;

// Info board
const infoBoardWidth = boardWidth - 100;
const infoBoardHeight = boardHeight;
const infoBoardX = boardX + boardWidth + 50;
const infoBoardY = boardY;

const fps = 60;
const gameTick = (fps / 2) + 10;

// Coordinates of a square in a piece relative to its base square (0)
const Dxdy = struct {
    dx: i8,
    dy: i8,
};

// Coordinates of the squares in a piece relative to its base square (0)
// Each piece exists in 4 orientations
const LocalCoords = [4][4]Dxdy;

const pieceI: LocalCoords = .{
    .{
        .{ .dx = 0, .dy = 0 },          //    3
        .{ .dx = 0, .dy = -1 },         //    2
        .{ .dx = 0, .dy = -2 },         //    1
        .{ .dx = 0, .dy = -3 },         //    0
    },
    .{  .{ .dx = 0, .dy = 0 },          //  3 0 1 2
        .{ .dx = 1, .dy = 0 },
        .{ .dx = 2, .dy = 0 },
        .{ .dx = -1, .dy = 0 },
    },
    .{
        .{ .dx = 0, .dy = 0 },          //    3
        .{ .dx = 0, .dy = -1 },         //    2
        .{ .dx = 0, .dy = -2 },         //    1
        .{ .dx = 0, .dy = -3 },         //    0
    },
    .{  .{ .dx = 0, .dy = 0 },          //  3 0 1 2
        .{ .dx = 1, .dy = 0 },
        .{ .dx = 2, .dy = 0 },
        .{ .dx = -1, .dy = 0 },
    },
};

const pieceJ: LocalCoords = .{
    .{
        .{ .dx = 0, .dy = 0 },          //    2
        .{ .dx = 0, .dy = -1 },         //    1
        .{ .dx = 0, .dy = -2 },         //  3 0
        .{ .dx = -1, .dy = 0 },
    },
    .{
        .{ .dx = 0, .dy = 0 },          //  3
        .{ .dx = 1, .dy = 0 },          //  2 0 1
        .{ .dx = -1, .dy = 0 },
        .{ .dx = -1, .dy = -1 },
    },
    .{
        .{ .dx = 0, .dy = 0 },          //    0 3
        .{ .dx = 0, .dy = 1 },          //    1
        .{ .dx = 0, .dy = 2 },          //    2
        .{ .dx = 1, .dy = 0 },
    },
    .{
        .{ .dx = 0, .dy = 0 },          //  2 0 1
        .{ .dx = 1, .dy = 0 },          //      3
        .{ .dx = -1, .dy = 0 },         //
        .{ .dx = 1, .dy = 1 },
    },
};

const pieceL: LocalCoords = .{
    .{
        .{ .dx = 0, .dy = 0 },          //    2
        .{ .dx = 0, .dy = -1 },         //    1
        .{ .dx = 0, .dy = -2 },         //    0 3
        .{ .dx = 1, .dy = 0 },
    },
    .{
        .{ .dx = 0, .dy = 0 },          //  2 0 1
        .{ .dx = 1, .dy = 0 },          //  3
        .{ .dx = -1, .dy = 0 },
        .{ .dx = -1, .dy = 1 },
    },
    .{
        .{ .dx = 0, .dy = 0 },          //  3 0
        .{ .dx = 0, .dy = 1 },          //    1
        .{ .dx = 0, .dy = 2 },          //    2
        .{ .dx = -1, .dy = 0 },
    },
    .{
        .{ .dx = 0, .dy = 0 },          //      3
        .{ .dx = 1, .dy = 0 },          //  2 0 1
        .{ .dx = -1, .dy = 0 },         //
        .{ .dx = 1, .dy = -1 },
    },
};

const pieceO: LocalCoords = .{
    .{
        .{ .dx = 0, .dy = 0 },          //    3 2
        .{ .dx = 1, .dy = 0 },          //    0 1
        .{ .dx = 1, .dy = -1 },
        .{ .dx = 0, .dy = -1 },
    },
    .{
        .{ .dx = 0, .dy = 0 },          //    3 2
        .{ .dx = 1, .dy = 0 },          //    0 1
        .{ .dx = 1, .dy = -1 },
        .{ .dx = 0, .dy = -1 },
    },
    .{
        .{ .dx = 0, .dy = 0 },          //    3 2
        .{ .dx = 1, .dy = 0 },          //    0 1
        .{ .dx = 1, .dy = -1 },
        .{ .dx = 0, .dy = -1 },
    },
    .{
        .{ .dx = 0, .dy = 0 },          //    3 2
        .{ .dx = 1, .dy = 0 },          //    0 1
        .{ .dx = 1, .dy = -1 },
        .{ .dx = 0, .dy = -1 },
    },
};

const pieceS: LocalCoords = .{
    .{
        .{ .dx = 0, .dy = 0 },          //      1 2
        .{ .dx = 0, .dy = -1 },         //    3 0
        .{ .dx = 1, .dy = -1 },
        .{ .dx = -1, .dy = 0 },
    },
    .{
        .{ .dx = 0, .dy = 0 },          //      3
        .{ .dx = 1, .dy = 0 },          //      0 1
        .{ .dx = 1, .dy = 1 },          //        2
        .{ .dx = 0, .dy = -1 },
    },
    .{
        .{ .dx = 0, .dy = 0 },          //      1 2
        .{ .dx = 0, .dy = -1 },         //    3 0
        .{ .dx = 1, .dy = -1 },
        .{ .dx = -1, .dy = 0 },
    },
    .{
        .{ .dx = 0, .dy = 0 },          //      3
        .{ .dx = 1, .dy = 0 },          //      0 1
        .{ .dx = 1, .dy = 1 },          //        2
        .{ .dx = 0, .dy = -1 },
    },
};

const pieceT: LocalCoords = .{
    .{
        .{ .dx = 0, .dy = 0 },          //    1 2 3
        .{ .dx = -1, .dy = -1 },        //      0
        .{ .dx = 0, .dy = -1 },
        .{ .dx = 1, .dy = -1 },
    },
    .{
        .{ .dx = 0, .dy = 0 },          //      2
        .{ .dx = 0, .dy = -1 },         //    3 1
        .{ .dx = 0, .dy = -2 },         //      0
        .{ .dx = -1, .dy = -1 },
    },
    .{
        .{ .dx = 0, .dy = 0 },          //      3
        .{ .dx = 1, .dy = 0 },          //    2 0 1
        .{ .dx = -1, .dy = 0 },
        .{ .dx = 0, .dy = -1 },
    },
    .{
        .{ .dx = 0, .dy = 0 },          //      2
        .{ .dx = 0, .dy = -1 },         //      1 3
        .{ .dx = 0, .dy = -2 },         //      0
        .{ .dx = 1, .dy = -1 },
    },
};

const pieceZ: LocalCoords = .{
    .{
        .{ .dx = 0, .dy = 0 },          //    2 1
        .{ .dx = 0, .dy = -1 },         //      0 3
        .{ .dx = -1, .dy = -1 },
        .{ .dx = 1, .dy = 0 },
    },
    .{
        .{ .dx = 0, .dy = 0 },          //        2
        .{ .dx = 1, .dy = 0 },          //      0 1
        .{ .dx = 1, .dy = -1 },         //      3
        .{ .dx = 0, .dy = 1 },
    },
    .{
        .{ .dx = 0, .dy = 0 },          //    2 1
        .{ .dx = 0, .dy = -1 },         //      0 3
        .{ .dx = -1, .dy = -1 },
        .{ .dx = 1, .dy = 0 },
    },
    .{
        .{ .dx = 0, .dy = 0 },          //        2
        .{ .dx = 1, .dy = 0 },          //      0 1
        .{ .dx = 1, .dy = -1 },         //      3
        .{ .dx = 0, .dy = 1 },
    },
};

// A piece is described by its local coordinates and its color
const Piece = struct {
    coords: *const LocalCoords,
    color: Color,
};

const numPieces = 7;
const pieces = [numPieces]Piece{
    .{ .coords = &pieceI, .color = Color.blue},
    .{ .coords = &pieceJ, .color = Color.dark_blue},
    .{ .coords = &pieceL, .color = Color.red},
    .{ .coords = &pieceO, .color = Color.brown},
    .{ .coords = &pieceS, .color = Color.magenta},
    .{ .coords = &pieceT, .color = Color.yellow},
    .{ .coords = &pieceZ, .color = Color.purple},
};

// Helps align the next piece
const centerOffset = [numPieces]Dxdy{
    .{.dx = -(blockSide/2), .dy = blockSide*3},     // I
    .{.dx = 0, .dy = blockSide*2},                  // J
    .{.dx = -blockSide, .dy = blockSide*2},         // L
    .{.dx = -blockSide, .dy = blockSide},           // O
    .{.dx = -(blockSide/2), .dy = blockSide},       // S
    .{.dx = -(blockSide/2), .dy = blockSide},       // T
    .{.dx = -(blockSide/2), .dy = blockSide},       // Z
};

// The board grid with the color for each cell
var board: [nRows][nCols]Color = undefined;

// For a given row, how many columns are occupied by pieces
var occupied_cols: [nRows]usize = undefined;
// How many rows were blasted with the latest piece
var blasted_rows: usize = 0;

// Falling piece properties
var falling_piece: usize = 0;
var falling_row: i32 = 0;
var falling_col: i32 = 0;
var falling_orientation: usize = 0;
var hard_fall = false;
var next_piece: usize = 0;

// Game properties
var paused = false;
// var dbg_paused = false;
var speed: usize = 1;
var score: usize = 0;
var lines: usize = 0;

pub fn main() !void {

    rl.initWindow(screenWidth, screenHeight, "Tetriz");
    defer rl.closeWindow();

    rl.setTargetFPS(fps);

    initGame();
    var timer: usize = 0;
    var game_over = false;

    while (!rl.windowShouldClose()) {
        checkKeys();
        rl.beginDrawing();
        defer rl.endDrawing();

        rl.clearBackground(rl.Color.black);

        if (game_over) {
            rl.drawText("GAME OVER", 270, 250, 40, rl.Color.red);
            const score_text = rl.textFormat("Final Score %d", .{score});
            rl.drawText(score_text, 285, 310, 30, rl.Color.white);
            rl.drawText("Press ENTER to play again or ESC to quit", 180, 360, 20, rl.Color.green);

            if (rl.isKeyPressed(rl.KeyboardKey.enter)) {
                game_over = false;
                initGame();
            }
            continue;
        }

        drawInfoBoard();
        drawBoard();
        drawBoardPieces();
        drawFallingPiece();
        // drawDebugText();

        // Handle "hard fall"
        if (hard_fall) {
            hard_fall = false;
            while (canMoveDown()) {
                falling_row += 1;
            }
        }

        // Handle board compaction
        if (blasted_rows != 0) {
            compactBoard();
            lines += blasted_rows;
            score += blasted_rows * blasted_rows * nCols;
            blasted_rows = 0;
            if (lines % 20 == 0) {
                speed += 1;
            }
            continue;
        }

        timer += 1;
        if (timer > (gameTick - speed)) {
            timer = 0;
            if (paused) {
                continue;
            }

            if (canMoveDown()) {
                falling_row += 1;
            } else {
                fixPiece();
                nextPiece();
                falling_row = 0;
                falling_col = nCols / 2;
                if (!canStart()) {
                    game_over = true;
                    continue;
                }
            }
        }
    }
}

// var dbgC: usize = 0;
// var dbgR: usize = 0;

// fn drawDebugText() void {
//     const text = rl.textFormat("r=%d, c=%d", .{dbgR,dbgC});
//     rl.drawText(text, 5, 5, 20, rl.Color.white);
// }

fn drawInfoBoard() void {
    const fontSize = 24;
    rl.drawRectangleLines(infoBoardX, infoBoardY, infoBoardWidth, infoBoardHeight, Color.gray);

    // Next
    drawNextPiece(fontSize);

    // Score
    var y: i32 = infoBoardY + 200;
    drawInfoPane(y, "Score", score, fontSize);
    
    // Speed
    y += fontSize * 3 + 2;  // Spacing between vertical panes
    drawInfoPane(y, "Speed", speed, fontSize);

    // Lines
    y += fontSize * 3 + 2;  // Spacing between vertical panes
    drawInfoPane(y, "Lines", lines, fontSize);
}

fn drawInfoPane(posY: i32, header: [:0]const u8, value: usize, fontSize: i32) void {
    drawInfoHeader(posY, header, fontSize);
    const value_text = rl.textFormat("%d", .{value});
    const len = rl.measureText(value_text, 20);
    const x = infoBoardX + @divTrunc(infoBoardWidth - len, 2);
    const y = posY + fontSize + 2;
    rl.drawText(value_text, x, y, fontSize, Color.white);
}

fn drawInfoHeader(posY: i32, header: [:0]const u8, fontSize: i32) void {
    const len = rl.measureText(header, fontSize);
    const x = infoBoardX + @divTrunc(infoBoardWidth - len, 2);
    rl.drawText(header, x, posY, fontSize, Color.white);
}

fn drawNextPiece(fontSize: i32) void {
    const piece = &pieces[next_piece];
    const color = piece.color;
    const coords = piece.coords[0];

    drawInfoHeader(infoBoardY + 20, "Next", fontSize);

    const baseX: i32 = infoBoardX + (infoBoardWidth / 2) + @as(i32,centerOffset[next_piece].dx);
    const baseY: i32 = infoBoardY + fontSize + 40 + @as(i32,centerOffset[next_piece].dy);

    for (coords) |d| {
        const x = baseX + d.dx * blockSide;
        const y = baseY + d.dy * blockSide;
        rl.drawRectangle(x, y, blockSide, blockSide, color);
        rl.drawRectangleLines(x, y, blockSide, blockSide, rl.Color.black);
    }
}

fn drawBoard() void {
    var width: i32 = boardWidth;
    var height: i32 = boardHeight;
    var x: i32 = boardX;
    var y: i32 = boardY;

    rl.drawRectangle(x, y, width, height, coBoard);
    // rl.drawRectangleLines(x, y, width, height, rl.Color.white);

    width = boardWidth;
    height = blockSide;
    for (0..nRows) |_| {
        rl.drawRectangleLines(x, y, width, height, coLines);
        y += blockSide;
    }

    x = boardX;
    y = boardY;
    width = blockSide;
    height = boardHeight;
    for (0..nCols) |_| {
        rl.drawRectangleLines(x, y, width, height, coLines);
        x += blockSide;
    }
}

fn drawBoardPieces() void {
    var r: i32 = maxRow;

    while (r >= 0) : (r -= 1) {
        const ru = @as(usize, @as(u32, @bitCast(r)));
        if (occupied_cols[ru] == 0) break;
        var c: i32 = 0;
        while (c < nCols) : (c += 1) {
            const cu = @as(usize, @as(u32, @bitCast(c)));
            if (cellNotEmpty(ru,cu)) {
                const x = boardX + c * blockSide;
                const y = boardY + r * blockSide;
                rl.drawRectangle(x, y, blockSide, blockSide, board[ru][cu]);
                rl.drawRectangleLines(x, y, blockSide, blockSide, rl.Color.black);
            }
        }
    }
}

inline fn cellNotEmpty(r: usize, c: usize) bool {
    return @as(u32,@bitCast(board[r][c])) != @as(u32,@bitCast(coBoard));
}

fn drawFallingPiece() void {
    const piece = &pieces[falling_piece];
    const color = piece.color;
    const coords = piece.coords[falling_orientation];
    for (coords) |d| {
        const r = falling_row + d.dy;
        const c = falling_col + d.dx;
        if (r >= 0 and r < nRows and c >= 0 and c < nCols) {
            const x = boardX + c * blockSide;
            const y = boardY + r * blockSide;
            rl.drawRectangle(x, y, blockSide, blockSide, color);
            rl.drawRectangleLines(x, y, blockSide, blockSide, rl.Color.black);
        }
    }
}

fn rotatePiece() void {
    falling_orientation = (falling_orientation + 1) % 4;
}

fn canMoveLeft() bool {
    const piece = &pieces[falling_piece];
    const coords = piece.coords[falling_orientation];
    for (coords) |d| {
        const c = falling_col + d.dx - 1;
        if (c < 0) {
            return false;
        }
    }
    return true;
}

fn canMoveRight() bool {
    const piece = &pieces[falling_piece];
    const coords = piece.coords[falling_orientation];
    for (coords) |d| {
        const c = falling_col + d.dx + 1;
        if (c > maxCol) {
            return false;
        }
    }
    return true;
}

fn canMoveDown() bool {
    const piece = &pieces[falling_piece];
    const coords = piece.coords[falling_orientation];
    for (coords) |d| {
        const r = falling_row + d.dy + 1;
        const c = falling_col + d.dx;

        if (r > maxRow) {
            return false;
        }

        if (r >= 0 and c >= 0) {
            const ru = @as(usize,@as(u32,@bitCast(r)));
            const cu = @as(usize,@as(u32,@bitCast(c)));
            if (cellNotEmpty(ru, cu)) {
                return false;
            }
        }
    }
    return true;
}

fn canRotate() bool {
    const nextOrientation = (falling_orientation + 1) % 4;
    const piece = &pieces[falling_piece];
    const coords = piece.coords[nextOrientation];
    for (coords) |d| {
        const c = falling_col + d.dx;
        if (c < 0 or c > maxCol) {
            return false;
        }
    }
    return true;
}

fn canStart() bool {
    const piece = &pieces[falling_piece];
    const coords = piece.coords[falling_orientation];
    for (coords) |d| {
        const r = falling_row + d.dy;
        const c = falling_col + d.dx;

        std.debug.assert(r < nRows and c < nCols);

        if (r >= 0 and c >= 0) {
            const ru = asUsize(r);
            const cu = asUsize(c);
            if (cellNotEmpty(ru, cu)) {
                return false;
            }
        }
    }
    return true;
}

inline fn asUsize(i: i32) usize {
    return @as(usize,@as(u32,@bitCast(i)));
}

fn checkKeys() void {
    if (rl.isKeyPressed(rl.KeyboardKey.up)) {
        if (canRotate()) {
            rotatePiece();
        }
        return;
    }
    if (rl.isKeyPressed(rl.KeyboardKey.down)) {
        hard_fall = true;
        return;
    }
    if (rl.isKeyPressed(rl.KeyboardKey.left)) {
        if (canMoveLeft()) {
            falling_col -= 1;
        }
        return;
    }
    if (rl.isKeyPressed(rl.KeyboardKey.right)) {
        if (canMoveRight()) {
            falling_col += 1;
        }
        return;
    }
    if (rl.isKeyPressed(rl.KeyboardKey.p)) {
        paused = !paused;
    }
}

fn choosePiece() usize {
    const next = rl.getRandomValue(0, numPieces - 1);
    return asUsize(next);
}

fn nextPiece() void {
    falling_piece = next_piece;
    next_piece = asUsize(rl.getRandomValue(0, numPieces - 1));
    falling_orientation = 0;
}

fn fixPiece() void {
    const piece = &pieces[falling_piece];
    const color = piece.color;
    const coords = piece.coords[falling_orientation];
    for (coords) |d| {
        const r = asUsize(falling_row + d.dy);
        const c = asUsize(falling_col + d.dx);
        // dbgR = r;
        // dbgC = c;
        if (r < nRows) {
            occupied_cols[r] += 1;
            if (c < nCols) {
                board[r][c] = color;
            }
            if (occupied_cols[r] == nCols) {
                blastRow(r);
            }
        }
    }
}

fn blastRow(r: usize) void {
    clearRow(r);
    blasted_rows += 1;
}

/// Set the color of all squares in a row to the board color
fn clearRow(r: usize) void {
    for (&board[r]) |*cel| {
            cel.* = coBoard;
    }
}

/// Initialize a row
fn initRow(r: usize) void {
    clearRow(r);
    occupied_cols[r] = 0;
}

/// Copy one board row to another
fn copyRow(dst: usize, src: usize) void {
    std.debug.assert(src != dst);
    @memcpy(&board[dst], &board[src]);
    occupied_cols[dst] = occupied_cols[src];
}

fn compactBoard() void {
    var dst: usize = maxRow;
    var src: usize = maxRow;

    // There's at least one blasted row (occupied_cols[r] == nCols)
    std.debug.assert(blasted_rows != 0);

    // Find first blasted row (bottom to top)
    while (occupied_cols[dst] != nCols) : (dst -= 1) {   // Skip non-blasted rows
        std.debug.assert(occupied_cols[dst] != 0);
        if (dst == 0) {
            return;
        }
    }

    src = dst - 1;

    while (true) {
        // Find next row to be moved down
        while (occupied_cols[src] == nCols) : (src -= 1) {  // Skip blasted rows
            if (src == 0) {
                return;
            }
        }

        if (occupied_cols[src] == 0) {  // Nothing else to move down
            break;
        }
        copyRow(dst, src);
        dst -= 1;
        src -= 1;
    }

    while (dst > src) : (dst -= 1) {
        initRow(dst);
    }
}

fn initGame() void {
    nextPiece();
    nextPiece();
    falling_orientation = 0;
    falling_row = 0;
    falling_col = nCols / 2;

    for (&board) |*row| {
        for (row) |*cel| {
            cel.* = coBoard;
        }
    }

    for (&occupied_cols) |*col| {
        col.* = 0;
    }

    // const r = maxRow;

    // board[r][5] = rl.Color.blue;
    // board[r][6] = rl.Color.blue;
    // board[r][7] = rl.Color.blue;
    // occupied_cols[r] = 3;
}