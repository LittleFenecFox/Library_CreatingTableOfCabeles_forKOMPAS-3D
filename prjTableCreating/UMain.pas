unit UMain;

interface
uses ksApi7,LibTool, Sysutils, ksAuto, System.Classes, System.Variants, System.Math, System.Generics.Defaults,
System.Generics.Collections, Winapi.ActiveX, Winapi.Windows;
// структура по данным кабеля
type
  structCabel = record
    nameOfCabel: string;
    lengthOfCabel: string;
    radiusOfCabel: string;
    sumOfLengths: string;
  end;

  procedure  LIBRARYENTRY( comm: UINT  ); stdcall;
  function   LIBRARYNAME : PAnsiChar;     Pascal;
  function LIBRARYID: Integer; stdcall;

  procedure getKompasApi(out disp: IDispatch; out kompasApp: IApplication; out doc: IKompasDocument3D; out docs: IDocuments);
  procedure threeGetCabeles(topPart: IPart7; doc: IKompasDocument3D);

var
  listOfCabeles: TList<structCabel>;
  oneCabel:  structCabel;

implementation

function LIBRARYID: Integer; stdcall;
begin
  Result:=1000;
end;

procedure LIBRARYENTRY( comm : UINT  );  stdcall;
var
  kompasApp: IApplication;
  doc: IKompasDocument3D;
  docs: IDocuments;
  disp: IDispatch;
  topPart: IPart7;
  I: Integer;
  msg: string;
begin
  if Assigned(listOfCabeles) then FreeAndNil(listOfCabeles);
  try
    case comm of
    101:
      begin
        listOfCabeles := TList<structCabel>.Create;
        getKompasApi(disp, kompasApp, doc, docs);
        if doc <> nil then
        begin
          topPart := doc.TopPart;
          threeGetCabeles(topPart, doc);
          if listOfCabeles.Count>0 then
          begin
            msg := '';
            for I := 0 to listOfCabeles.Count-1 do
              msg := msg + listOfCabeles[I].nameOfCabel + ' ' +
                listOfCabeles[I].lengthOfCabel + ' ' +
                listOfCabeles[I].radiusOfCabel + #13#10;
            ksMessage(msg);
          end
          else
            ksMessage('Сборка не содержит кабелей');
        end;
      end;
    end;
  finally
    FreeAndNil(listOfCabeles);
  end;
end;

function LIBRARYNAME : PAnsiChar;  Pascal;
begin
  Result:='Таблица';
end;

procedure getKompasApi(out disp: IDispatch; out kompasApp: IApplication; out doc: IKompasDocument3D; out docs: IDocuments);
begin
  disp := IDispatch(CreateKompasApplication);
  if disp = nil then Exit;

  kompasApp := disp as IApplication;
  if not Supports(kompasApp.ActiveDocument, IKompasDocument3D, doc) then
  begin
    ksMessage('3D документ не открыт');
    doc := nil;
    Exit;
  end;

  docs := kompasApp.Documents;
end;

procedure threeGetCabeles(topPart: IPart7; doc: IKompasDocument3D);
var
  I, dashPos, secondSpacePos: Integer;
  indOle: OleVariant;
  name, num, radius: string;
  probCabel: IPart7;
  parts: IParts7;

  sourceParams: ISourcePart7Params;

begin
  parts:=topPart.Parts;
  for I := 0 to parts.Count-1 do
  begin
    indOle:=I;
    probCabel:=parts.Item[indOle] as IPart7;
    name:=probCabel.Name;

    if (Pos('кабел', name)<>0) or (Pos('Кабел', name)<>0) then
    begin
      if Supports(probCabel, ISourcePart7Params, sourceParams) then
      begin
        name:=sourceParams.sourceName;
      end
      else
        name:=probCabel.Name;

      dashPos:=LastDelimiter('-', name);
      num:= Copy(name, dashPos+1, Length(name)-1);

      secondSpacePos:=LastDelimiter(' ',name);
      radius:=Copy(name, 1, secondSpacePos-1);
      secondSpacePos:=LastDelimiter(' ',radius);
      radius:=Copy(radius, secondSpacePos+1, Length(radius)-1);

      oneCabel.nameOfCabel:=name;
      oneCabel.lengthOfCabel:=num;
      oneCabel.radiusOfCabel:=radius;
      listOfCabeles.Add(oneCabel);
    end;
    threeGetCabeles(probCabel, doc);
  end;

end;

initialization
finalization
begin
end;
end.
