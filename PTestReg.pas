unit PTestReg;

interface

uses SysUtils, Classes, Dialogs, DesignIntf, DesignEditors, TypInfo, Forms, Controls,
  WMControls;

  procedure Register;

implementation

procedure Register;
begin
  RegisterComponents('Wise Midea Controls', [TWMTitleBar, TWMPanel, TWMThumbnail, TWMThumbnailList, TWMTestList,
                                             TWMTrayIcon, TWMHistogramGraph]);
end;

end.
