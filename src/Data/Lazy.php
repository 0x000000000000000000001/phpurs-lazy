<?php

final class Phpurs_Lazy
{
    public $f;
    public $v;
    public bool $done = false;
    public function __construct($f)
    {
        $this->f = $f;
    }
    public static function of($v): self
    {
        $self = new self(null);
        $self->v = $v;
        $self->done = true;
        return $self;
    }
    public function force()
    {
        if ($this->done) {
            return $this->v;
        }
        $v = ($this->f)(null);
        $this->v = $v;
        $this->f = null;
        $this->done = true;
        return $v;
    }
    public function __invoke($arg = null)
    {
        if ($this->done) {
            return $this->v;
        }
        $v = ($this->f)($arg);
        $this->v = $v;
        $this->f = null;
        $this->done = true;
        return $v;
    }
}

$exports['force'] = function ($l) {
    if ($l instanceof Phpurs_Lazy) {
        return $l->done ? $l->v : $l->force();
    }
    return $l(null);
};

$exports['defer'] = function ($f) {
    return new Phpurs_Lazy($f);
};

return $exports;
