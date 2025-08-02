unit Unit2;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls;

type
  TfrmChangeSchedule = class(TForm)
    Label1: TLabel;
    rbChangeOnly: TRadioButton;
    rbChangeAfter: TRadioButton;
    btnConfirm: TButton;
    btnCancel: TButton;
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmChangeSchedule: TfrmChangeSchedule;

implementation

{$R *.dfm}

end.
