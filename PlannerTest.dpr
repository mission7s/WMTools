program PlannerTest;

uses
  Forms,
  PlannerTestForm in 'PlannerTestForm.pas' {Form1},
  Unit2 in 'Unit2.pas' {frmChangeSchedule};

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
