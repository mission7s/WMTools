{
    TWMTimeLine - draws lines with scale indications
    Copyright (C) 2001  JWB Software

    This library is free software; you can redistribute it and/or
    modify it under the terms of the GNU Lesser General Public
    License as published by the Free Software Foundation; either
    version 2.1 of the License, or (at your option) any later version.

    This library is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
    Lesser General Public License for more details.

    You should have received a copy of the GNU Lesser General Public
    License along with this library; if not, write to the Free Software
    Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307  USA

    Web:   http://people.zeelandnet.nl/famboek/scaleline/
    Email: jwbsoftware@zeelandnet.nl
}

unit WMTimeLine;

interface

uses
  Controls,Math,Classes,Windows,Messages, SysUtils, Dialogs, Graphics;

const
  FrameRate23_98: Double = 23.98;
  FrameRate29_97: Double = 29.97;
  FrameRate59_94: Double = 59.94;

type
  TWMTimeLine = class(TCustomControl)
  private
    { Private declarations }
    FSteps: Integer;

    FFrameCount: Cardinal;
    FFrameRate: Double;
    FFrameStep: Integer;
    FFrameGap: Integer;

    FFrameSkip: Integer;

    FSeconds: Cardinal;
    FBarGap: Integer;
    FBarLarge: Integer;
    FBarSmall: Integer;

    procedure SetSteps(Value: Integer);

    procedure SetSeconds(Value: Cardinal);

    procedure UpdateScrollRange;

    procedure WMHScroll(var Msg: TWMHScroll); message WM_HSCROLL;
    procedure WMSize(var Msg: TWMSize); message WM_SIZE;

    function DoControlMsg(ControlHandle: HWnd; var Message): Boolean;
  protected
    { Protected declarations }
    procedure Paint; override;

    procedure CreateParams(var Params: TCreateParams); override;
    procedure CreateWnd; override;
    procedure AdjustClientRect(var Rect: TRect); override;
    procedure WM_ERASEBKGN(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  public
    { Public declarations }
  published
    { Published declarations }
    constructor Create(AOwner: TComponent); override;

    property Align;
    property Anchors;
    property ParentFont;

    property Steps: Integer read FSteps write SetSteps stored True default 10;

    property Seconds: Cardinal read FSeconds write SetSeconds stored True default 100;
  end;

  procedure Register;

  function FrameToTimeCode(AFrame: Integer; AFrameRate: Double): String;
  function SampleTimeToTimeCode(ASampleTime: Double; AFrameRate: Double): String;
  function TimeCodeToSampleTime(ATC: String; AFrameRate: Double): Double;

implementation

procedure Register;
begin
  RegisterComponents('Custom', [TWMTimeLine]);
end;

function FrameToTimeCode(AFrame: Integer; AFrameRate: Double): String;
const
  INIT_TIMECODE = '00:00:00:00';
var
  HH, MI, SS, FF: Cardinal;
  F: Cardinal;
  RatePerFrame: Word;
  DropFrame: Boolean;
begin
  DropFrame := (AFrameRate = FrameRate23_98) or
               (AFrameRate = FrameRate29_97) or
               (AFrameRate = FrameRate59_94);

  RatePerFrame := Round(AFrameRate);

  F := AFrame;

  if F <= 0 then
  begin
    Result := INIT_TIMECODE;
    exit;
  end;

  if F > 0 then F := F - 1;
  if DropFrame then
  begin
    HH := (F div (RatePerFrame * 3600));
    F  := (F mod (RatePerFrame * 3600));
    MI := (F div (RatePerFrame * 60));

    if (AFrameRate = FrameRate23_98) and ((MI mod 5) <> 0) then F := (F mod (RatePerFrame * 60)) + 1
    else if (AFrameRate = FrameRate23_98) and (AFrame <> 1) and ((MI mod 5) = 0) then F := (F mod (RatePerFrame * 60)) + 2
    else if (AFrameRate = FrameRate29_97) and ((MI mod 10) <> 0) then F := (F mod (RatePerFrame * 60)) + 2
    else if (AFrameRate = FrameRate59_94) and ((MI mod 10) <> 0) then F := (F mod (RatePerFrame * 60)) + 4
    else F := (F mod (RatePerFrame * 60));
    if (F >= (RatePerFrame * 60)) then
    begin
      Inc(MI);
      Dec(F, (RatePerFrame * 60));
      if MI > 60 then
      begin
        Inc(HH);
        Dec(MI, 60);
      end;

      if (AFrameRate = FrameRate23_98) and ((MI mod 5) <> 0) then F := F + 1
      else if (AFrameRate = FrameRate23_98) and (AFrame <> 1) and ((MI mod 5) = 0) then F := F + 2
      else if (AFrameRate = FrameRate29_97) and ((MI mod 10) <> 0) then F := F + 2
      else if (AFrameRate = FrameRate59_94) and ((MI mod 10) <> 0) then F := F + 4;
    end;
  end
  else
  begin
    HH := (F div (RatePerFrame * 3600));
    F  := (F mod (RatePerFrame * 3600));
    MI := (F div (RatePerFrame * 60));
    F  := (F mod (RatePerFrame * 60));
  end;
  SS := (F div RatePerFrame);
  F  := (F mod RatePerFrame);
  FF := (F);

  Result := Format('%.2d:%.2d:%.2d:%.2d', [HH, MI, SS, FF]);
end;

function SampleTimeToTimeCode(ASampleTime: Double; AFrameRate: Double): String;
var
  HH, MI, SS, FF: Cardinal;
  MSec: Cardinal;
  MilliSec: Double;
  RatePerFrame: Word;
  DropFrame: Boolean;
begin
  DropFrame := (AFrameRate = FrameRate23_98) or
               (AFrameRate = FrameRate29_97) or
               (AFrameRate = FrameRate59_94);

  RatePerFrame := Round(AFrameRate);

  MilliSec := ASampleTime * 1000;
  MSec := Trunc(MilliSec);
  HH   := MSec div 3600000;
  MSec := MSec mod 3600000;
  MI   := MSec div 60000;
  MSec := MSec mod 60000;
  SS   := MSec div 1000;
  MSec := MSec mod 1000;

  FF := Trunc(MSec * AFrameRate / 1000);

  if (DropFrame) then
  begin
    if (AFrameRate = FrameRate23_98) and (FF = 0) and (SS = 0) and ((MI mod 5) <> 0) then FF := 1
    else if (AFrameRate = FrameRate23_98) and (ASampleTime <> 0) and (FF = 0) and (SS = 0) and ((MI mod 5) = 0) then FF := 2
    else if (AFrameRate = FrameRate29_97) and (FF = 0) and (SS = 0) and ((MI mod 10) <> 0) then FF := 2
    else if (AFrameRate = FrameRate59_94) and (FF = 0) and (SS = 0) and ((MI mod 10) <> 0) then FF := 4;
  end;

  Result := Format('%.2d:%.2d:%.2d:%.2d', [HH, MI, SS, FF]);
end;

function TimeCodeToSampleTime(ATC: String; AFrameRate: Double): Double;
var
  HH, MI, SS, FF: Cardinal;
  RatePerFrame: Word;
  DropFrame: Boolean;
begin
  Result := 0;
  if Length(ATC) < 11 then exit;

  DropFrame := (AFrameRate = FrameRate23_98) or
               (AFrameRate = FrameRate29_97) or
               (AFrameRate = FrameRate59_94);

  RatePerFrame := Round(AFrameRate);

  try
    HH := StrToInt(Copy(ATC, 1, 2));
    MI := StrToInt(Copy(ATC, 4, 2));
    SS := StrToInt(Copy(ATC, 7, 2));
    FF := StrToInt(Copy(ATC, 10, 2));

    if (DropFrame) then
    begin
      if (AFrameRate = FrameRate23_98) and (FF = 0) and (SS = 0) and ((MI mod 5) <> 0) then FF := 1
      else if (AFrameRate = FrameRate23_98) and (HH <> 0) and (MI <> 0) and (FF = 0) and (SS = 0) and ((MI mod 5) = 0) then FF := 2
      else if (AFrameRate = FrameRate29_97) and (FF = 0) and (SS = 0) and ((MI mod 10) <> 0) then FF := 2
      else if (AFrameRate = FrameRate59_94) and (FF = 0) and (SS = 0) and ((MI mod 10) <> 0) then FF := 4;

      if AFrameRate <> 0 then
        Result := (HH * (3600) + MI * (60) + SS + (FF / AFrameRate))
      else
        Result := (HH * (3600) + MI * (60) + SS);
    end
    else
    begin
      if RatePerFrame <> 0 then
        Result := (HH * (3600) + MI * (60) + SS + (FF / RatePerFrame))
      else
        Result := (HH * (3600) + MI * (60) + SS);
    end;
  except
    Result := 0;
  end;
end;

procedure TWMTimeLine.CreateParams(var Params: TCreateParams);
begin
  inherited;
{  if Width < FSteps * FSeconds * 6 then
  begin
//    Params.Style := (Params.Style or WS_HSCROLL);
  end;}
  Params.ExStyle := Params.ExStyle + WS_EX_TRANSPARENT;
end;

procedure TWMTimeLine.CreateWnd;
begin
  inherited;
end;

procedure TWMTimeLine.AdjustClientRect(var Rect: TRect);
var
  BevelSize: Integer;
begin
  inherited AdjustClientRect(Rect);
//  InflateRect(Rect, -BorderWidth, -BorderWidth);
  BevelSize := 100;
//  if BevelOuter <> bvNone then Inc(BevelSize, BevelWidth);
//  if BevelInner <> bvNone then Inc(BevelSize, BevelWidth);
  InflateRect(Rect, 300, 300);
end;

procedure TWMTimeLine.WM_ERASEBKGN(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

constructor TWMTimeLine.Create(AOwner: TComponent);
begin
  inherited;
  ControlStyle := [csAcceptsControls, csCaptureMouse, csClickEvents,
    csSetCaption, csOpaque, csDoubleClicks, csReplicatable];

//  ControlStyle := ControlStyle - [csOpaque];

  FFrameCount := 180000;
  FFrameRate  := 29.97;
  FFrameStep  := 15;
  FFrameGap   := 7;
  FFrameSkip  := 30;



  FSteps := 10;

  FSeconds  := 100;
  FBarGap   := 14;
  FBarLarge := 20;
  FBarSmall := 10;

{  if Width < FSteps * FSeconds * 6 then
  begin
//    Params.Style := (Params.Style or WS_HSCROLL);
  end;}
end;

procedure TWMTimeLine.Paint;
var
  I: Integer;
  iLine, iStep, iPos, iLength: Integer;
  TC: String;
begin
  inherited;
  Canvas.Brush.Color := clWhite;
  Canvas.FillRect(ClientRect);

  I := 1;
  while (I <= FFrameCount + 1) do
//  for I := 0 to FFrameCount - 1 do
  begin
    iPos := (I div FFrameSkip) * FFrameGap;
    if ((I div FFrameSkip) mod FFrameStep) = 0 then
    begin
      TC := FrameToTimeCode(I, FFrameRate);

      SetBkMode(Canvas.Handle, TransParent);
      Canvas.TextOut(iPos - Canvas.TextWidth(TC) div 2, 0, TC);
      Canvas.MoveTo(iPos, FBarGap);
      Canvas.LineTo(iPos, FBarGap + FBarLarge);
    end
    else
    begin
      Canvas.MoveTo(iPos, FBarGap + FBarLarge - FBarSmall);
      Canvas.LineTo(iPos, FBarGap + FBarLarge);
    end;
    Inc(I, FFrameSkip);
  end;
  exit;



{  Canvas.MoveTo(0,0);
  Canvas.LineTo(Self.Width,0); }

{  Canvas.MoveTo(0,0);
  Canvas.LineTo(0,Round(Height/2));

{  Canvas.MoveTo(Width-1,0);
  Canvas.LineTo(Width-1,Round(Height/2)); }

  iPos := 0;
  iLength := 0;

  iPos := 0;
  iLength := 0;

{  for iLine := 1 to FSteps-1 do
  begin
    iStep := Round((Self.Width-iLength) / ((FSteps+1)-iLine));
    iLength := iLength + iStep;

    iPos := iPos + iStep;
    Canvas.MoveTo(iPos,0);
    Canvas.LineTo(iPos,Round(Height/2));
  end;  }

  for iLine := 0 to (FSeconds * 6) do
  begin
{    iStep := Round((Self.Width-iLength) / ((FSteps+1)-iLine));
    iLength := iLength + iStep; }

    iPos := iLine * FSteps;
    if (iLine mod 6) = 0 then
    begin
      SetBkMode(Canvas.Handle, TransParent);
      Canvas.TextOut(iPos, 0, IntToStr(iLine div 6));
      Canvas.MoveTo(iPos, FBarGap);
      Canvas.LineTo(iPos, FBarGap + FBarLarge);
    end
    else
    begin
      Canvas.MoveTo(iPos, FBarGap + FBarLarge - FBarSmall);
      Canvas.LineTo(iPos, FBarGap + FBarLarge);
    end;
  end;
end;

procedure TWMTimeLine.SetSteps(Value: Integer);
begin
  Visible := False;
  FSteps := Value;
  Refresh;
  Update;
  Canvas.Refresh;
  Visible := True;
end;

procedure TWMTimeLine.SetSeconds(Value: Cardinal);
var
  Style: Integer;
begin
  if FSeconds <> Value then
  begin
    FSeconds := Value;

{    Style := GetWindowLong(Handle, GWL_STYLE);
//    ShowMessage(IntToStr(Width));
//    ShowMessage(IntToStr(FSteps * FSeconds * 6));
    if Width < FSteps * FSeconds * 6 then
    begin
//    ShowMessage(IntToStr(FSteps * FSeconds * 6));
//          SetWindowLong(Handle, GWL_STYLE,
//                        GetWindowLong(Handle, GWL_STYLE) or(WS_HSCROLL or WS_VSCROLL));
      SetWindowLong(Handle, GWL_STYLE, Style or WS_HSCROLL);// and not WS_VSCROLL)
      end
    else
      SetWindowLong(Handle, GWL_STYLE, Style or WS_HSCROLL); }

//    CreateWnd;
    RecreateWnd;
//    Invalidate;
  end;
end;

function TWMTimeLine.DoControlMsg(ControlHandle: HWnd; var Message): Boolean;
var
  Control: TWinControl;
begin
  DoControlMsg := False;
  Control := FindControl(ControlHandle);
  if Control <> nil then
    with TMessage(Message) do
    begin
      Result := Control.Perform(Msg + CN_BASE, WParam, LParam);
      DoControlMsg := True;
    end;
end;

procedure TWMTimeLine.UpdateScrollRange;
var
  Pos, Min, Max: Integer;
begin
//  ShowMessage(IntToStr((FFrameCount div FFrameSkip) * FFrameGap));
  Max := (FFrameCount div FFrameSkip) * FFrameGap;
  if not SetScrollRange(Handle, SB_HORZ, 0, (FFrameCount div FFrameSkip) * FFrameGap, True) then ShowMessage('1');
  GetScrollRange(Handle, Pos, Min, Max);
//  ShowMessage(IntToStr(Max));
end;

procedure TWMTimeLine.WMHScroll(var Msg: TWMHScroll);
var
  Pos: Integer;
begin
  Pos := GetScrollPos(Handle, SB_HORZ);
  SetScrollPos(Handle, SB_HORZ, Pos + 1000, True);
//  if not DoControlMsg(Msg.ScrollBar, Msg) then inherited;
end;

procedure TWMTimeLine.WMSize(var Msg: TWMSize);
var
  A: Integer;
begin
  inherited;
  UpdateScrollRange;
//  if UseRightToLeftAlignment then Invalidate;
end;

end.
