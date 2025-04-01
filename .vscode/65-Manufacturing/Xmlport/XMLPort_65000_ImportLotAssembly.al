xmlport 65000 "NXT Import Assembly Lot"
{
    Caption = 'Import Lot Assembly Order';
    Format = VariableText;
    Direction = Import;
    TextEncoding = UTF8;
    UseRequestPage = false;
    TableSeparator = '<NewLine>';

    schema
    {
        textelement(RootNodeName)
        {
            tableelement(ImportLotAssembly; "Reservation Entry")
            {
                UseTemporary = true;
                AutoSave = false;
                // fieldelement(A; ImportLotAssembly.Description) { }
                // fieldelement(B; ImportLotAssembly."Item No.") { }
                // fieldelement(C; ImportLotAssembly."Lot No.") { }
                // fieldelement(D; ImportLotAssembly."Quantity (Base)") { }
                // fieldelement(E; ImportLotAssembly."Expiration Date") { }

                textelement(PostingDate) { }
                textelement(ItemNo) { }
                textelement(LotNo) { }
                textelement(Quantity) { }
                textelement(Exp_date) { }

                trigger OnAfterInsertRecord()
                var
                    Date: Integer;
                    Month: Integer;
                    Year: Integer;
                    Posting_Date: Date;
                    ExpDate: Date;
                    QRQuantity, QuantityKG, QuantityG : Decimal;
                    Items: Record Item;
                begin
                    if PostingDate = 'pack_date' then
                        exit;

                    Clear(EntryNo);
                    Window.UPDATE(1, TotalRecNo);

                    Evaluate(Date, CopyStr(PostingDate, 1, 2));
                    Evaluate(Month, CopyStr(PostingDate, 3, 2));
                    Evaluate(Year, CopyStr(PostingDate, 5, 2));
                    Year += 2000;
                    Posting_Date := DMY2Date(Date, Month, Year);

                    AssemblyHeader.Reset();
                    AssemblyHeader.SetRange("Posting Date", Posting_Date);
                    AssemblyHeader.SetRange("Item No.", ItemNo);
                    if AssemblyHeader.FindFirst() then begin
                        TotalRecNo += 1;
                        ResevationEnt.Reset();
                        if ResevationEnt.FindLast() then
                            EntryNo := ResevationEnt."Entry No." + 1;

                        Evaluate(Date, CopyStr(Exp_date, 1, 2));
                        Evaluate(Month, CopyStr(Exp_date, 3, 2));
                        Evaluate(Year, CopyStr(Exp_date, 5, 2));

                        Year += 2000;
                        ExpDate := DMY2Date(Date, Month, Year);

                        Clear(QuantityKG);
                        Clear(QuantityG);
                        Clear(QRQuantity);
                        Evaluate(QuantityKG, CopyStr(Quantity, 1, 2));
                        Evaluate(QuantityG, CopyStr(Quantity, 3, 3));
                        QRQuantity := Round(QuantityKG + (QuantityG / 1000), 0.00001, '=');

                        if not Items.Get(AssemblyHeader."Item No.") then
                            Items.Init();

                        ResevationEnt.Reset();
                        ResevationEnt.SetRange("Source ID", AssemblyHeader."No.");
                        ResevationEnt.SetRange("Item No.", AssemblyHeader."Item No.");
                        ResevationEnt.SetRange("Source Subtype", 900);
                        ResevationEnt.SetRange("Source Subtype", 1);
                        ResevationEnt.SetRange("Lot No.", LotNo);
                        if ResevationEnt.FindFirst() then
                            exit;

                        ResevationEnt.Init();
                        ResevationEnt.Validate("Source ID", AssemblyHeader."No.");
                        ResevationEnt.Validate("Reservation Status", ResevationEnt."Reservation Status"::Surplus);
                        ResevationEnt.Validate("Source Type", 900);
                        ResevationEnt.Validate("Source Subtype", 1);
                        ResevationEnt.Validate("Item Tracking", ResevationEnt."Item Tracking"::"Lot No.");
                        ResevationEnt.Validate("Entry No.", EntryNo);
                        ResevationEnt.Validate("Item No.", AssemblyHeader."Item No.");
                        ResevationEnt.Validate("Lot No.", LotNo);
                        ResevationEnt.Validate("Location Code", AssemblyHeader."Location Code");

                        if AssemblyHeader."Unit of Measure Code" = 'KG' then begin
                            ResevationEnt.Validate("Quantity (Base)", "Convert UoM"(QRQuantity, AssemblyHeader."Unit of Measure Code", Items."Base Unit of Measure", AssemblyHeader."Item No."));
                            ResevationEnt.Validate("NXT Quantity KG", QRQuantity);
                        end
                        else begin
                            ResevationEnt.Validate("Quantity (Base)", "Convert UoM"(1, AssemblyHeader."Unit of Measure Code", Items."Base Unit of Measure", AssemblyHeader."Item No."));
                            ResevationEnt.Validate("NXT Quantity KG", QRQuantity);
                        end;

                        ResevationEnt.Validate("Expiration Date", ExpDate);
                        ResevationEnt.Validate(Positive, true);
                        ResevationEnt.Validate("Creation Date", Today);
                        ResevationEnt.Validate("Expected Receipt Date", AssemblyHeader."Posting Date");
                        ResevationEnt.Validate("Created By", UserId);
                        ResevationEnt.Insert();
                    end;
                end;
            }
        }
    }
    trigger OnPreXmlPort()
    begin
        Window.OPEN(
        'Import Item\\' +
        'จำนวนข้อมูล     #1#########\'
        );

    end;

    trigger OnPostXmlPort()
    begin
        if TotalRecNo > 0 then
            Message('Import Complete %1 Record', TotalRecNo)
        else
            Message('Import failed. Please check data before insert.');
    end;

    var
        TotalRecNo: Integer;
        Window: Dialog;
        ResevationEnt: Record "Reservation Entry";
        AssemblyHeader: Record "Assembly Header";
        EntryNo: Integer;
        Assembly_Previous: Text;

    procedure "Convert UoM"(Quantity: Decimal; FromUoM: Code[10]; ToUoM: Code[10]; ItemNo: Code[20]): Decimal
    var
        ItemUoMFrom: Record "Item Unit of Measure";
        ItemUoMTo: Record "Item Unit of Measure";
        FactorFrom: Decimal;
        FactorTo: Decimal;
    begin
        if not ItemUoMFrom.Get(ItemNo, FromUoM) then
            exit(0);

        if not ItemUoMTo.Get(ItemNo, ToUoM) then
            exit(0);

        FactorFrom := ItemUoMFrom."Qty. per Unit of Measure";
        FactorTo := ItemUoMTo."Qty. per Unit of Measure";

        if FactorFrom = 0 then
            exit(0);

        if FactorTo = 0 then
            exit(0);

        exit(Quantity * (FactorFrom / FactorTo));
    end;
}