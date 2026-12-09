unit unit4;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, FileUtil, Forms, Controls, Graphics, Dialogs,
  StdCtrls, GraphType, IntfGraphics, LCLType, LCLProc, LCLIntf, ExtCtrls,
  ExtDlgs, fpImage, crt, FPWritePNM, math;

type

  { TForm1 }

  TForm1 = class(TForm)
    Button1: TButton;
    Button2: TButton;
    Button3: TButton;
    Edit1: TEdit;
    Image1: TImage;
    Label1: TLabel;
    OpenDialog1: TOpenDialog;
    SavePictureDialog1: TSavePictureDialog;
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
  private
  public
  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

{ ---------- Те же вспомогательные процедуры, что и у тебя ---------- }

procedure arceq(x0, y0, r, x1,y1,x2,y2:real; canvas:TCanvas);
var x,y,kp,bp:real;
 inv:integer;
begin
 if x1>=x2 then inv:=-1 else inv:=1;
 if x1=x2 then x1:=x1+0.1/r;
 kp:=(y1-y2)/(x1-x2);
 bp:=y1-x1*kp;
 x:=0;
 y:=r;
 while x<y do
 begin
 y:=sqrt(sqr(r)-sqr(x));
 if inv*((y0+y)-(kp*(x0+x)+bp))<=0 then
 canvas.Pixels[floor(x0+x),floor(y0+y)]:=canvas.Pen.Color;
 if inv*((y0-y)-(kp*(x0+x)+bp))<=0 then
 canvas.Pixels[floor(x0+x),floor(y0-y)]:=canvas.Pen.Color;
 if inv*((y0+y)-(kp*(x0-x)+bp))<=0 then
 canvas.Pixels[floor(x0-x),floor(y0+y)]:=canvas.Pen.Color;
 if inv*((y0-y)-(kp*(x0-x)+bp))<=0 then
 canvas.Pixels[floor(x0-x),floor(y0-y)]:=canvas.Pen.Color;
 x:=x+1
 end;
 while y>=0 do
 begin
 x:=sqrt(sqr(r)-sqr(y));
 if inv*((y0+y)-(kp*(x0+x)+bp))<=0 then
 canvas.Pixels[floor(x0+x),floor(y0+y)]:=canvas.Pen.Color;
 if inv*((y0-y)-(kp*(x0+x)+bp))<=0 then
 canvas.Pixels[floor(x0+x),floor(y0-y)]:=canvas.Pen.Color;
 if inv*((y0+y)-(kp*(x0-x)+bp))<=0 then
 canvas.Pixels[floor(x0-x),floor(y0+y)]:=canvas.Pen.Color;
 if inv*((y0-y)-(kp*(x0-x)+bp))<=0 then
 canvas.Pixels[floor(x0-x),floor(y0-y)]:=canvas.Pen.Color;
 y:=y-1
 end;
end;

procedure arcparam(x0, y0, r, x1,y1,x2,y2:real; canvas:TCanvas);
var x,y,tau,tau0,sa,ea:real;
begin
 if x1=x0 then if y1>y0 then sa:=pi/2 else sa:=3*pi/2
 else sa:=arctan((y1-y0)/(x1-x0));
 if x2=x0 then if y2>y0 then ea:=pi/2 else ea:=3*pi/2
 else ea:=arctan((y2-y0)/(x2-x0));
 if x1<x0 then sa:=pi+sa;
 if x2<x0 then ea:=pi+ea;
 if sa<0 then sa:=sa+2*pi;
 if ea<0 then ea:=ea+2*pi;
 if sa>ea then ea:=ea+2*pi;
 tau0:=1/r;
 tau:=sa;
 while tau<ea do
 begin
 x:=x0+r*cos(tau);
 y:=y0+r*sin(tau);
 canvas.Pixels[floor(x),floor(y)]:=canvas.Pen.Color;
 tau:=tau+tau0;
 end;
end;

procedure arcbrez(x0, y0, r, x1,y1,x2,y2:integer; canvas:TCanvas);
const pi=3.1415926;
var x,y,delta,spx,epx,spy,epy,sag,eag,sp,ep:integer;
 sa,ea,rs,re,t:real;
 dr,inv:boolean;
begin
 x:=0;
 y:=R;
 delta:=2-2*r;
 rs:=sqrt(sqr(x1-x0)+sqr(y1-y0));
 re:=sqrt(sqr(x2-x0)+sqr(y2-y0));
 sa:=arcsin((y1-y0)/rs);
 ea:=arcsin((y2-y0)/re);
 if x1<x0 then sa:=pi-sa;
 if x2<x0 then ea:=pi-ea;
 if sa<0 then sa:=sa+2*pi;
 if ea<0 then ea:=ea+2*pi;
 inv:=false;
 if sa>ea then
 begin
 t:=sa; sa:=ea; ea:=t;
 inv:=true;
 end;
 sag:=round(sa*360/2/pi);
 eag:=round(ea*360/2/pi);
 spx:=round(x0+r*cos(sa));
 spy:=round(y0+r*sin(sa));
 epx:=round(x0+r*cos(ea));
 epy:=round(y0+r*sin(ea));
 while x<=y do
 begin
 dr:=false;
 if (sag<=45)and(eag>=0) then
 begin
 if (sag>=0) then sp:=spy else sp:=y0;
 if (eag<45) then ep:=epy else ep:=y0+r;
 if (y0+x>=sp) and (y0+x<=ep) then dr:=true;
 end;
 if (dr and (not inv)) or (inv and (not dr)) then
 canvas.Pixels[x0+y,y0+x]:=canvas.Pen.Color;
 dr:=false;
 if (sag<90) and (eag>=45) then
 begin
 if (sag>=45) then sp:=spx else sp:=x0+r;
 if (eag<90) then ep:=epx else ep:=x0;
 if (x0+x <= sp) and (x0+x >= ep) then dr:=true;
 end;
 if (dr and (not inv)) or (inv and (not dr)) then
 canvas.Pixels[x0+x,y0+y]:=canvas.Pen.Color;
 dr:=false;
 if (sag<135) and (eag>=90) then
 begin
 if (sag>=90) then sp:=spx else sp:=x0;
 if (eag<135) then ep:=epx else ep:=x0-r;
 if (x0-x <= sp) and (x0-x >= ep) then dr:=true;
 end;
 if (dr and (not inv)) or (inv and (not dr)) then
 canvas.Pixels[x0-x,y0+y]:=canvas.Pen.Color;
 dr:=false;
 if (sag<180) and (eag>=135) then
 begin
 if (sag>=135) then sp:=spy else sp:=y0+r;
 if (eag<180) then ep:=epy else ep:=y0;
 if (y0+x <= sp) and (y0+x >= ep) then dr:=true;
 end;
 if (dr and (not inv)) or (inv and (not dr)) then
 canvas.Pixels[x0-y,y0+x]:=canvas.Pen.Color;
 dr:=false;
 if (sag<225) and (eag>=180) then
 begin
 if (sag>=180) then sp:=spy else sp:=y0;
 if (eag<225) then ep:=epy else ep:=y0-r;
 if (y0-x <= sp) and (y0-x >= ep) then dr:=true;
 end;
 if (dr and (not inv)) or (inv and (not dr)) then
 canvas.Pixels[x0-y,y0-x]:=canvas.Pen.Color;
 dr:=false;
 if (sag<270) and (eag>=225) then
 begin
 if (sag>=225) then sp:=spx else sp:=x0-r;
 if (eag<270) then ep:=epx else ep:=x0;
 if (x0-x >= sp) and (x0-x <= ep) then dr:=true;
 end;
 if (dr and (not inv)) or (inv and (not dr)) then
 canvas.Pixels[x0-x,y0-y]:=canvas.Pen.Color;
 dr:=false;
 if (sag<315) and (eag>=270) then
 begin
 if (sag>=270) then sp:=spx else sp:=x0;
 if (eag<315) then ep:=epx else ep:=x0+r;
 if (x0+x >= sp) and (x0+x <= ep) then dr:=true;
 end;
 if (dr and (not inv)) or (inv and (not dr)) then
 canvas.Pixels[x0+x,y0-y]:=canvas.Pen.Color;
 dr:=false;
 if (sag<360) and (eag>=315) then
 begin
 if (sag>=315) then sp:=spy else sp:=y0-r;
 if (eag<360) then ep:=epy else ep:=y0;
 if (y0-x >= sp) and (y0-x <= ep) then dr:=true;
 end;
 if (dr and (not inv)) or (inv and (not dr)) then
 canvas.Pixels[x0+y,y0-x]:=canvas.Pen.Color;
 if (delta<0) and (2*(delta+y)-1<=0) then
 begin
 x:=x+1;
 delta:=delta+2*x+1
 end
 else
 if (delta>0) and (2*(delta-x)-1>0) then
 begin
 y:=y-1;
 delta:=delta-2*y+1
 end
 else
 begin
 x:=x+1;
 y:=y-1;
 delta:=delta+2*(x-y)
 end;
 end;
end;

{ ---------- ОБЩАЯ ПРОЦЕДУРА: строит вписанную и описанную окружности ---------- }
{ и сам пятиугольник. Вызывается из Button1 (сторона из Edit1)            }
{ и из Button3 (сторона из SVG).                                            }
procedure DrawPentagon(a: Integer; Image1: TImage);
var
  bord: Integer;
  r1, r2: Real;                 // r1 — вписанная, r2 — описанная
  xo, yo: Real;                 // центр
  vx, vy: array[0..4] of Real;  // 5 вершин пятиугольника (на описанной)
  i, j: Integer;
  x1,y1,x2,y2: Real;
begin
  if a <= 0 then Exit;
  bord := 30;
  // Радиусы правильного пятиугольника по стороне a
  r1 := a / (2 * Tan(Pi / 5));   // вписанная  ≈ 0.6882·a
  r2 := a / (2 * Sin(Pi / 5));   // описанная ≈ 0.8507·a

  with Image1.Picture.Bitmap do
  begin
    Clear;
    PixelFormat := pf24bit;
    Width  := Round(2 * r2) + 2 * bord;
    Height := Round(2 * r2) + 2 * bord;
    Canvas.Brush.Color := RGB(255,255,255);
    Canvas.FillRect(0,0,Width,Height);
    xo := Width / 2;
    yo := Height / 2;

    // 5 вершин: верхняя под углом -90°, далее +72°
    for i := 0 to 4 do
    begin
      vx[i] := xo + r2 * cos(-Pi/2 + i * 2*Pi/5);
      vy[i] := yo + r2 * sin(-Pi/2 + i * 2*Pi/5);
    end;

    // --- Стороны пятиугольника (5 линий) ---
    canvas.Pen.Color := RGB(127,127,127);
    for i := 0 to 4 do
      canvas.line(Round(vx[i]), Round(vy[i]),
                  Round(vx[(i+1) mod 5]), Round(vy[(i+1) mod 5]));

    // --- 1) По уравнению окружности (arceq) ---
    // Рисуем 5 дуг: между вершинами i и i+1 (по внешней окружности r2)
    // и по внутренней окружности r1 (вершины на ней — те же углы, радиус r1)
    canvas.Pen.Color := RGB(191,191,255);
    for i := 0 to 4 do
    begin
      j := (i+1) mod 5;
      // описанная
      arceq(xo, yo, r2, vx[i], vy[i], vx[j], vy[j], canvas);
    end;
    for i := 0 to 4 do
    begin
      j := (i+1) mod 5;
      // вписанная: те же углы, но радиус r1
      x1 := xo + r1 * cos(-Pi/2 + i * 2*Pi/5);
      y1 := yo + r1 * sin(-Pi/2 + i * 2*Pi/5);
      x2 := xo + r1 * cos(-Pi/2 + j * 2*Pi/5);
      y2 := yo + r1 * sin(-Pi/2 + j * 2*Pi/5);
      arceq(xo, yo, r1, x1, y1, x2, y2, canvas);
    end;

    // --- 2) Параметрическое (arcparam) ---
    canvas.Pen.Color := RGB(255,191,191);
    for i := 0 to 4 do
    begin
      j := (i+1) mod 5;
      arcparam(xo, yo, r2, vx[i], vy[i], vx[j], vy[j], canvas);
    end;
    for i := 0 to 4 do
    begin
      j := (i+1) mod 5;
      x1 := xo + r1 * cos(-Pi/2 + i * 2*Pi/5);
      y1 := yo + r1 * sin(-Pi/2 + i * 2*Pi/5);
      x2 := xo + r1 * cos(-Pi/2 + j * 2*Pi/5);
      y2 := yo + r1 * sin(-Pi/2 + j * 2*Pi/5);
      arcparam(xo, yo, r1, x1, y1, x2, y2, canvas);
    end;

    // --- 3) Брезенхем (arcbrez) ---
    canvas.Pen.Color := RGB(191,255,191);
    for i := 0 to 4 do
    begin
      j := (i+1) mod 5;
      arcbrez(Round(xo), Round(yo), Round(r2),
              Round(vx[i]), Round(vy[i]), Round(vx[j]), Round(vy[j]), canvas);
    end;
    for i := 0 to 4 do
    begin
      j := (i+1) mod 5;
      x1 := xo + r1 * cos(-Pi/2 + i * 2*Pi/5);
      y1 := yo + r1 * sin(-Pi/2 + i * 2*Pi/5);
      x2 := xo + r1 * cos(-Pi/2 + j * 2*Pi/5);
      y2 := yo + r1 * sin(-Pi/2 + j * 2*Pi/5);
      arcbrez(Round(xo), Round(yo), Round(r1),
              Round(x1), Round(y1), Round(x2), Round(y2), canvas);
    end;

    // --- 4) Встроенный Arc ---
    canvas.Pen.Color := RGB(127,127,127);
    for i := 0 to 4 do
    begin
      j := (i+1) mod 5;
      canvas.Arc(Round(xo-r2), Round(yo-r2), Round(xo+r2), Round(yo+r2),
                 Round(vx[i]), Round(vy[i]), Round(vx[j]), Round(vy[j]));
    end;
    for i := 0 to 4 do
    begin
      j := (i+1) mod 5;
      x1 := xo + r1 * cos(-Pi/2 + i * 2*Pi/5);
      y1 := yo + r1 * sin(-Pi/2 + i * 2*Pi/5);
      x2 := xo + r1 * cos(-Pi/2 + j * 2*Pi/5);
      y2 := yo + r1 * sin(-Pi/2 + j * 2*Pi/5);
      canvas.Arc(Round(xo-r1), Round(yo-r1), Round(xo+r1), Round(yo+r1),
                 Round(x1), Round(y1), Round(x2), Round(y2));
    end;
  end;
end;

{ ---------- Кнопка 1: построить по стороне из Edit1 ---------- }
procedure TForm1.Button1Click(Sender: TObject);
var a: Integer;
begin
  a := StrToIntDef(Edit1.Text, 100);
  DrawPentagon(a, Image1);
end;

{ ---------- Кнопка 2: сохранить (как было) ---------- }
procedure TForm1.Button2Click(Sender: TObject);
var img: TLazIntfImage;
begin
  if SavePictureDialog1.Execute then begin
    img := Image1.Picture.Bitmap.CreateIntfImage;
    try
      SaveImageToPNMFile(img, ChangeFileExt(SavePictureDialog1.FileName,'.pbm'), true);
    finally
      img.Free;
    end;
  end;
end;

{ ---------- Кнопка 3: прочитать сторону из SVG и построить ---------- }
function svgval(s,n:string):real;
var p,q:integer;
 t:string;
begin
 p:=Pos(n+'="',s);
 if p=0 then begin result:=0; exit; end;
 p:=p+Length(n)+2;
 t:=Copy(s,p,Length(s));
 q:=Pos('"',t);
 t:=Copy(t,1,q-1);
 t:=StringReplace(t,'.',DecimalSeparator,[rfReplaceAll]);
 result:=StrToFloat(t);
end;

procedure TForm1.Button3Click(Sender: TObject);
var i, a: Integer;
    s: string;
    f: TStringList;
begin
  if OpenDialog1.Execute then
  begin
    f := TStringList.Create;
    f.LoadFromFile(OpenDialog1.FileName);
    a := 0;
    for i := 0 to f.Count - 1 do
    begin
      s := Trim(f[i]);
      if Pos('<rect', s) > 0 then a := Round(svgval(s, 'width'));
    end;
    f.Free;
    if a <= 0 then
    begin
      ShowMessage('В SVG не найден квадрат');
      Exit;
    end;
    DrawPentagon(a, Image1);
  end;
end;

end.
