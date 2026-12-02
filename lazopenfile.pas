{ This file was automatically created by Lazarus. Do not edit!
  This source is only used to compile and install the package.
 }

unit LazOpenFile;

{$warn 5023 off : no warning about unused units}
interface

uses
  LofRegister, LofCore, LofScanner, LofSettings, LofIde, LofDialog,
  LofOptions, LofStrings, LazarusPackageIntf;

implementation

procedure Register;
begin
  RegisterUnit('LofRegister', @LofRegister.Register);
end;

initialization
  RegisterPackage('LazOpenFile', @Register);
end.
