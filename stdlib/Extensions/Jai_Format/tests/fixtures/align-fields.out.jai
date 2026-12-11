Layer_Image :: struct {
    layer:          *tiled.Layer;
    // A comment does not end the run.
    texture:        rl.Texture; // trailing
    x, y:           float = 1; @note
    using #as base: Entity;

    after_blank: int;
    b:           int;
    inferred := 4;
    c:      int;
    longer: int;
    LIMIT: int : 4;
    d: int;
    nested: struct {
        p:      int;
        second: int;
    };
    union {
        e:       int;
        longest: float;
    }
    callback: (a: int, bb: string) -> bool;
    z:        [2] int = .[1, 2];
    héé:      int;
    multi: [2] int = .[
        1,
        2,
    ];
    #if DEBUG {
        id:   int;
        name: string;
    } else {
        id:            int;
        serial_number: int;
    }
    f :: () {
        a: int;
        longer: int;
    }
    // jaifmt: off
    q:   int;
    long_one: int;
    // jaifmt: on
    r:   int;
    rrr: int;
}

Poly :: struct(T: Type, N: int) #modify {
    x: int;
    longer: int;
    return true;
} {
    items: [N] T;
    n:     int;
}

Kind :: enum {
    A :: 1;
    LONG :: 2;
}

make :: (a: int, longer: int) -> int {
    a: int;
    longer: int;
    v: struct {
        a:      int;
        longer: int;
    };
    return 0;
}
