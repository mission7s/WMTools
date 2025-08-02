unit PlannerTestForm;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, WMPlanner, StdCtrls, CMLabel, WMTimeLine;

type
  TForm1 = class(TForm)
    WMPlanner1: TWMPlanner;
    Button1: TButton;
    WMTimeLine1: TWMTimeLine;
    procedure FormCreate(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure WMPlanner1BandDragOverEvent(Sender, Source: TObject; X,
      Y: Integer; State: TDragState; var Accept: Boolean);
    procedure WMTimeLine1TrackDragOverEvent(Sender, Source: TObject; X,
      Y: Integer; State: TDragState; var Accept: Boolean);
    procedure WMPlanner1BandDragDropEvent(Sender, Source: TObject; X,
      Y: Integer);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

uses DateUtils, Unit2;

{$R *.dfm}

procedure TForm1.FormCreate(Sender: TObject);
var
  A: TBandAttribute;
  B: TBand;
  T: TTrack;
begin
  B := WMPlanner1.Groups[0].Bands.Add;
  B.Attribute.StartTime := StrToDateTime('2013-02-25 坷傈 04:00:00');// IncDay(WMPlanner1.TimeZoneProperty.DisplayStart, 1);
  B.Attribute.EndTime := IncMinute(B.Attribute.StartTime, 120);
  B.Attribute.Caption := 'Caption';
  B.Attribute.Title := '力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格';
//  B.Attribute.Cycle := True;
  B.Attribute.CycleType := ctday;
  B.Attribute.CycleWeeks := [cwMon, cwTue, cwThu, cwSat, cwSun];
  B.Attribute.CycleExpireDate := StrToDateTime('2113-02-28 坷傈 12:00:00');

  B := WMPlanner1.Groups[0].Bands.Add;
  B.Attribute.StartTime := StrToDateTime('2013-02-25 坷傈 01:00:00');// IncDay(WMPlanner1.TimeZoneProperty.DisplayStart, 1);
  B.Attribute.EndTime := IncMinute(B.Attribute.StartTime, 120);
  B.Attribute.Caption := 'Caption';
  B.Attribute.Title := '力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格';
//  B.Attribute.Cycle := True;
  B.Attribute.CycleType := ctday;
  B.Attribute.CycleWeeks := [cwMon, cwTue, cwThu, cwSat, cwSun];
  B.Attribute.CycleExpireDate := StrToDateTime('2113-02-28 坷傈 12:00:00'); 

  B := WMPlanner1.Groups[1].Bands.Add;
  B.Attribute.StartTime := StrToDateTime('2013-02-25 坷傈 04:00:00');// IncDay(WMPlanner1.TimeZoneProperty.DisplayStart, 1);
  B.Attribute.EndTime := IncMinute(B.Attribute.StartTime, 120);
  B.Attribute.Caption := 'Caption';
  B.Attribute.Title := '力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格';
//  B.Attribute.Cycle := True;
  B.Attribute.CycleType := ctday;
  B.Attribute.CycleWeeks := [cwMon, cwTue, cwThu, cwSat, cwSun];
  B.Attribute.CycleExpireDate := StrToDateTime('2113-02-28 坷傈 12:00:00');

  B := WMPlanner1.Groups[1].Bands.Add;
  B.Attribute.StartTime := StrToDateTime('2013-02-25 坷傈 01:00:00');// IncDay(WMPlanner1.TimeZoneProperty.DisplayStart, 1);
  B.Attribute.EndTime := IncMinute(B.Attribute.StartTime, 120);
  B.Attribute.Caption := 'Caption';
  B.Attribute.Title := '力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格';
//  B.Attribute.Cycle := True;
  B.Attribute.CycleType := ctday;
  B.Attribute.CycleWeeks := [cwMon, cwTue, cwThu, cwSat, cwSun];
  B.Attribute.CycleExpireDate := StrToDateTime('2113-02-28 坷傈 12:00:00');



  A := TBandAttribute.Create(nil);
  A.StartTime := StrToDateTime('2013-02-25 坷傈 01:00:00');// IncDay(WMPlanner1.TimeZoneProperty.DisplayStart, 1);
  A.EndTime := IncMinute(B.Attribute.StartTime, 120);
  A.Caption := 'Caption';
  A.Title := '力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格力格';
//  A.Cycle := True;
  A.CycleType := ctday;
  A.CycleWeeks := [cwMon, cwTue, cwThu, cwSat, cwSun];
  A.CycleExpireDate := StrToDateTime('2014-02-28 坷傈 12:00:00');

  B := WMPlanner1.Groups[2].Bands.Add(A);
  B.Attribute.StartTime := StrToDateTime('2013-02-25 坷傈 02:00:00');

  B := WMPlanner1.Groups[3].Bands.Add(A);
  B.Attribute.StartTime := StrToDateTime('2013-02-25 坷傈 02:00:00');
  A.Free;

  T := WMTimeLine1.VideoCompositions[0].Tracks.Add;
  T.InPoint := 0;
  T.OutPoint := 100;
  T.Duration := 100;
end;

procedure TForm1.Button1Click(Sender: TObject);
begin
  WMPlanner1.Groups[0].Bands[0].Attribute.EndTime := IncMinute(WMPlanner1.Groups[0].Bands[0].Attribute.StartTime, 240);
end;

procedure TForm1.WMPlanner1BandDragOverEvent(Sender, Source: TObject; X,
  Y: Integer; State: TDragState; var Accept: Boolean);
begin
  Accept := True;
end;

procedure TForm1.WMTimeLine1TrackDragOverEvent(Sender, Source: TObject; X,
  Y: Integer; State: TDragState; var Accept: Boolean);
begin
  Accept := True;
end;

procedure TForm1.WMPlanner1BandDragDropEvent(Sender, Source: TObject; X,
  Y: Integer);
var
  I, J: Integer;
  Band, NewBand: TBand;
  NextStart, NextEnd, ExpireDate: TDateTime;
begin
  with WMPlanner1 do
  begin
    for I := 0 to DragBands.Count - 1 do
    begin
      Band := FindBandByGUID(DragBands[I].BandGUID);
      if Band <> nil then
      begin
        for J := 0 to DragBands[I].DragDisplays.Count - 1 do
        begin
//          if (DragBands[I].SelectedDisplays[J].DisplayStart = Band.Attribute.StartTime) and
//             (DragBands[I].SelectedDisplays[J].DisplayEnd = Band.Attribute.EndTime) then
          begin
            if Band.Attribute.Cycle then
            begin
              frmChangeSchedule := TfrmChangeSchedule.Create(Self);
              if frmChangeSchedule.ShowModal = mrOK then
              begin
                if frmChangeSchedule.rbChangeOnly.Checked then
                begin
                  if DragBands[I].DragDisplays[J].DisplayStart < IncDay(Band.Attribute.CycleExpireDate, 1) then
                  begin
                    NewBand := Band.DragTargetGroup.Bands.Add(Band.Attribute);
                    NextStart := DragBands[I].SelectedDisplays[J].DisplayStart;
                    NextEnd   := DragBands[I].SelectedDisplays[J].DisplayEnd;

                    NewBand.GetNextCycleTime(NextStart, NextEnd, NextStart, NextEnd, 1);
//                    ShowMessage(DateTimeToStr(NextStart));

                    NewBand.Attribute.StartTime := NextStart;
                    NewBand.Attribute.EndTime := NextEnd;
                  end;

                  if (DragBands[I].DragDisplays[J].DisplayStart > Band.Attribute.StartTime) and
                     (DragBands[I].SelectedDisplays[J].DisplayStart <> Band.Attribute.StartTime) then
                  begin
                    NewBand := Band.DragTargetGroup.Bands.Add(Band.Attribute);
                    NextStart := Band.Attribute.StartTime;
                    NextEnd   := Band.Attribute.EndTime;
                    ExpireDate := IncDay(DragBands[I].DragDisplays[J].DisplayStart, -1);

//                    NewBand.GetNextCycleTime(NextStart, NextEnd, NextStart, NextEnd, -1);

                    NewBand.Attribute.StartTime := NextStart;
                    NewBand.Attribute.EndTime := NextEnd;
                    NewBand.Attribute.CycleExpireDate := ExpireDate;
                  end;

                  Band.Attribute.StartTime := DragBands[I].DragDisplays[J].DisplayStart;
                  Band.Attribute.EndTime := DragBands[I].DragDisplays[J].DisplayEnd;
                  Band.Attribute.Cycle := False;
                end
                else if frmChangeSchedule.rbChangeAfter.Checked then
                begin
                  if (DragBands[I].DragDisplays[J].DisplayStart > Band.Attribute.StartTime) and
                     (DragBands[I].SelectedDisplays[J].DisplayStart <> Band.Attribute.StartTime) then
                  begin
                    NewBand := Band.DragTargetGroup.Bands.Add(Band.Attribute);
                    NextStart := Band.Attribute.StartTime;
                    NextEnd   := Band.Attribute.EndTime;
                    ExpireDate := IncDay(DragBands[I].DragDisplays[J].DisplayStart, -1);

//                    NewBand.GetNextCycleTime(NextStart, NextEnd, NextStart, NextEnd, -1);

                    NewBand.Attribute.StartTime := NextStart;
                    NewBand.Attribute.EndTime := NextEnd;
                    NewBand.Attribute.CycleExpireDate := ExpireDate;
                  end;
                  Band.Attribute.StartTime := DragBands[I].DragDisplays[J].DisplayStart;
                  Band.Attribute.EndTime := DragBands[I].DragDisplays[J].DisplayEnd;
                end;
              end;
            end
            else
            begin
//              Band.Selected := False;
              Band.Attribute.StartTime := DragBands[I].DragDisplays[J].DisplayStart;
              Band.Attribute.EndTime := DragBands[I].DragDisplays[J].DisplayEnd;
{              Band.SelectedDisplays[J].DisplayStart := Band.Attribute.StartTime;
              Band.SelectedDisplays[J].DisplayEnd := Band.Attribute.EndTime;
              Band.SelectedDisplayUpdates;  }
//              Band.Selected := True;
            end;
          end;
        end;
      end;
    end;
  end;
end;

end.
