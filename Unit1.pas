unit Unit1;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, WMTools;

type
  TForm1 = class(TForm)
    Button1: TButton;
    Button2: TButton;
    Button3: TButton;
    Button4: TButton;
    WMFilterGraph1: TWMFilterGraph;
    WMVideoScreenEx21: TWMVideoScreenEx2;
    Button5: TButton;
    Button6: TButton;
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure Button4Click(Sender: TObject);
    procedure Button5Click(Sender: TObject);
    procedure Button6Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

procedure TForm1.Button1Click(Sender: TObject);
begin
WMFilterGraph1.Active := False;
WMFilterGraph1.Active := True;
WMFilterGraph1.RenderFile('C:\Documents and Settings\ºÀ\My Documents\My Videos\wmv\513516F01_1_05-T1-25-197.wmv');
end;

procedure TForm1.Button2Click(Sender: TObject);
begin
WMFilterGraph1.Play;
end;

procedure TForm1.Button3Click(Sender: TObject);
begin
WMFilterGraph1.Pause;

end;

procedure TForm1.Button4Click(Sender: TObject);
begin
WMFilterGraph1.Stop;

end;

procedure TForm1.Button5Click(Sender: TObject);
begin
WMVideoScreenEx21.ColorControl.Brightness := 750;
WMVideoScreenEx21.ColorControl.Contrast := 10000;
WMVideoScreenEx21.ColorControl.Gamma := 1;
WMVideoScreenEx21.ColorControl.Hue := 0;
WMVideoScreenEx21.ColorControl.Saturation := 10000;
WMVideoScreenEx21.ColorControl.Sharpness := 5;
end;

procedure TForm1.Button6Click(Sender: TObject);
begin
  WMVideoScreenEx21.ColorControl.RestoreDefault;
end;

end.
