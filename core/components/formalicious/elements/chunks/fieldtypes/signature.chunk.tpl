<div class="form-group [[!+error:notempty=`has-error`]]">
    <label>[[!+title]][[!+required:notempty=`*`:empty=``]]:</label>
    <div class="form-control--wrapper form-control--signature">
        <canvas
            id="signature_canvas_[[!+uniqid]]"
            class="signature-canvas [[!+error:notempty=`error`]]"
            width="600"
            height="200"
            style="touch-action:none;"
        ></canvas>
        <input type="hidden" id="[[!+name]]" name="[[!+name]]" value="[[!+value]]" />
        <button type="button" class="signature-clear" data-signature-uid="[[!+uniqid]]">Wissen</button>
        [[!+error]]
    </div>
    [[!+description:notempty=`<div class="form-control--description">[[!+description]]</div>`]]
</div>
<script>
(function () {
    var uid    = '[[!+uniqid]]';
    var canvas = document.getElementById('signature_canvas_' + uid);
    var input  = document.getElementById('[[!+name]]');

    if (!canvas || !input) { return; }

    var ctx     = canvas.getContext('2d');
    var drawing = false;

    ctx.lineWidth   = 2;
    ctx.lineCap     = 'round';
    ctx.lineJoin    = 'round';
    ctx.strokeStyle = '#000000';

    /* Restore a previously submitted (but invalidated) signature */
    if (input.value && input.value.indexOf('data:image/') === 0) {
        var restore = new Image();
        restore.onload = function () { ctx.drawImage(restore, 0, 0); };
        restore.src = input.value;
    }

    function getXY(e) {
        var rect   = canvas.getBoundingClientRect();
        var scaleX = canvas.width  / rect.width;
        var scaleY = canvas.height / rect.height;
        var src    = e.touches ? e.touches[0] : e;
        return {
            x: (src.clientX - rect.left) * scaleX,
            y: (src.clientY - rect.top)  * scaleY
        };
    }

    function onStart(e) {
        e.preventDefault();
        drawing = true;
        var p = getXY(e);
        ctx.beginPath();
        ctx.moveTo(p.x, p.y);
    }

    function onMove(e) {
        if (!drawing) { return; }
        e.preventDefault();
        var p = getXY(e);
        ctx.lineTo(p.x, p.y);
        ctx.stroke();
    }

    function onEnd() {
        if (!drawing) { return; }
        drawing = false;
        input.value = canvas.toDataURL('image/png');
    }

    canvas.addEventListener('mousedown',  onStart);
    canvas.addEventListener('mousemove',  onMove);
    canvas.addEventListener('mouseup',    onEnd);
    canvas.addEventListener('mouseleave', onEnd);
    canvas.addEventListener('touchstart', onStart, { passive: false });
    canvas.addEventListener('touchmove',  onMove,  { passive: false });
    canvas.addEventListener('touchend',   onEnd);

    var clearBtn = document.querySelector('[data-signature-uid="' + uid + '"].signature-clear');
    if (clearBtn) {
        clearBtn.addEventListener('click', function () {
            ctx.clearRect(0, 0, canvas.width, canvas.height);
            input.value = '';
        });
    }
}());
</script>
