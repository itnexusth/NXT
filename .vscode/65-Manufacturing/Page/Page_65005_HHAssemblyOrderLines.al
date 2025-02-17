page 65005 "NXT HH Assembly Order Subform"
{
    PageType = ListPart;
    SourceTable = "BWK HH Transaction Line";
    Caption = 'Lines';
    MultipleNewLines = true;
    AutoSplitKey = true;
    InsertAllowed = true;
    ModifyAllowed = true;
    DeleteAllowed = true;
    // SourceTableView = where("BWK Journal Type" = filter(<> 'Negative Adjmt.'));

    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field("BWK Journal Type"; Rec."BWK Journal Type")
                {
                    ApplicationArea = All;
                }
                field("BWK Item No."; Rec."BWK Item No.")
                {
                    ApplicationArea = All;
                    Caption = 'No.';
                }
                field("BWK Item Name"; Rec."BWK Item Name")
                {
                    ApplicationArea = All;
                    Caption = 'Description';
                }
                field("BWK Unit"; Rec."BWK Unit")
                {
                    ApplicationArea = All;
                }
                field("BWK Location Code"; Rec."BWK Location Code")
                {
                    ApplicationArea = All;
                }
                field("BWK Bin Code"; Rec."BWK Bin Code")
                {
                    ApplicationArea = All;
                }
                field("BWK Quantity"; Rec."BWK Quantity")
                {
                    ApplicationArea = All;
                    Editable = true;
                    // Editable = Rec."BWK Journal Type" = Rec."BWK Journal Type"::"Positive Adjmt.";
                    trigger OnValidate()
                    var
                        TrackingLines: Record "BWK HH Transaction Line Lot";
                        TransLines: Record "BWK HH Transaction Line";
                        PositiveQty: Decimal;
                        NegativeQty: Decimal;
                        TransHeader: Record "BWK HH Transaction Header";
                    begin
                        TrackingLines.Reset();
                        TrackingLines.SetFilter("BWK Document Type", '%1', Rec."BWK Document Type");
                        TrackingLines.SetFilter("BWK Document No.", '%1', Rec."BWK Document No.");
                        TrackingLines.SetFilter("BWK Line No.", '%1', Rec."BWK Line No.");
                        if TrackingLines.FindFirst() then begin
                            UpdateItemLot(TrackingLines, 0D, Rec."BWK Quantity");
                        end;

                        // TransHeader.Reset();
                        // TransHeader.SetFilter("BWK Document Type", '%1', Rec."BWK Document Type");
                        // TransHeader.SetFilter("BWK No.", '%1', Rec."BWK Document No.");
                        // if TransHeader.FindFirst() then begin
                        //     Rec."BWK Unit Cost" := TransHeader."BWK Unit Cost";
                        //     Rec.Modify();
                        // end;
                    end;
                }
                field("BWK Lot No."; Rec."BWK Lot No.")
                {
                    ApplicationArea = All;
                }
                field("BWK Exp Date"; Rec."BWK Exp Date")
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        TrackingLines: Record "BWK HH Transaction Line Lot";
                    begin
                        TrackingLines.Reset();
                        TrackingLines.SetFilter("BWK Document Type", '%1', Rec."BWK Document Type");
                        TrackingLines.SetFilter("BWK Document No.", '%1', Rec."BWK Document No.");
                        TrackingLines.SetFilter("BWK Line No.", '%1', Rec."BWK Line No.");
                        if TrackingLines.FindFirst() then begin
                            UpdateItemLot(TrackingLines, Rec."BWK Exp Date", Rec."BWK Quantity");
                        end;
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ItemTracking)
            {
                ApplicationArea = All;
                Caption = 'Item Tracking Line';
                Image = ItemTracing;
                trigger OnAction()
                var
                    TransactionLineLot: page "BWK HH Transaction Line Lot";
                    HHTransHeader: Record "BWK HH Transaction Header";
                    Item: Record Item;
                    ErrorText001: Label 'Item Tracking Code must have a value in Item: No.=%1. It cannot be zero or empty.';
                begin
                    // HHTransHeader.Get(Rec."BWK Document Type", Rec."BWK Document No.");
                    // HHTransHeader.TestField("BWK Status", HHTransHeader."BWK Status"::Open);
                    // if HHTransHeader."BWK Document Type" <> HHTransHeader."BWK Document Type"::"Assembly Order" then
                    //     HHTransHeader.TestField("BWK Location Code");

                    Item.Get(Rec."BWK Item No.");
                    if Item."Item Tracking Code" = '' then
                        Error(ErrorText001, Rec."BWK Item No.");

                    Clear(TransactionLineLot);
                    if ((Rec."BWK Document Type" = Rec."BWK Document Type"::"Purchase Return Shipment") or
                    (Rec."BWK Document Type" = Rec."BWK Document Type"::"Sales Return Receipt")) then
                        TransactionLineLot.Editable(false)
                    else
                        TransactionLineLot.Editable(true);
                    TransactionLineLot.SetDocument(Rec."BWK Document Type", Rec."BWK Document No.", Rec."BWK Line No.", Rec."BWK Qty. Confirm", Rec."BWK Item Tracking Code", Rec."BWK Item No.", Rec."BWK Location Code");
                    TransactionLineLot.RunModal();
                end;
                //End insert 20240712 by NM <<<
            }

            action(DeleteAllLine)
            {
                ApplicationArea = All;
                Caption = 'ลบบรรทัดทั้งหมด';
                Image = DeleteRow;
                Enabled = CanEdit;
                trigger OnAction()
                var
                    lrecHHTransactionLine: Record "BWK HH Transaction Line";
                    lrecHHTransactionHeader: Record "BWK HH Transaction Header";
                begin
                    if (Rec."BWK Document Type" = Rec."BWK Document Type"::"Assembly Order") or
                    (Rec."BWK Document Type" = Rec."BWK Document Type"::"Phys. Inventory") or
                    (Rec."BWK Document Type" = Rec."BWK Document Type"::"Purchase Receipt") or
                    (Rec."BWK Document Type" = Rec."BWK Document Type"::"Purchase Return Shipment") or
                    (Rec."BWK Document Type" = Rec."BWK Document Type"::"Sales Return Receipt") or
                    (Rec."BWK Document Type" = Rec."BWK Document Type"::"Sales Shipment") or
                    (Rec."BWK Document Type" = Rec."BWK Document Type"::"Transfer Shipment") or
                    (Rec."BWK Document Type" = Rec."BWK Document Type"::"Transfer Receipt") then begin
                        lrecHHTransactionLine.Reset();
                        lrecHHTransactionLine.SetFilter("BWK Document Type", '%1', Rec."BWK Document Type");
                        lrecHHTransactionLine.SetFilter("BWK Document No.", '%1', Rec."BWK Document No.");
                        if lrecHHTransactionLine.FindFirst() then
                            if Confirm('คุณต้องการลบบรรทัดทั้งหมดใช่หรือไม่', false) then begin
                                lrecHHTransactionLine.Reset();
                                lrecHHTransactionLine.SetFilter("BWK Document Type", '%1', Rec."BWK Document Type");
                                lrecHHTransactionLine.SetFilter("BWK Document No.", '%1', Rec."BWK Document No.");
                                If lrecHHTransactionLine.FindFirst() then
                                    lrecHHTransactionLine.DeleteAll(true);

                                lrecHHTransactionHeader.Reset();
                                lrecHHTransactionHeader.SetFilter("BWK Document Type", '%1', Rec."BWK Document Type");
                                lrecHHTransactionHeader.SetFilter("BWK No.", '%1', Rec."BWK Document No.");
                                If lrecHHTransactionHeader.FindFirst() then begin
                                    lrecHHTransactionHeader."BWK Order No." := '';
                                    lrecHHTransactionHeader."BWK Location Code" := '';
                                    lrecHHTransactionHeader."BWK Bin Code" := '';
                                    lrecHHTransactionHeader."BWK To Location Code" := '';
                                    lrecHHTransactionHeader."BWK To Bin Code" := '';
                                    lrecHHTransactionHeader."BWK Vendor Invoice No." := '';
                                    lrecHHTransactionHeader."BWK Vendor Cr. Memo No." := '';
                                    lrecHHTransactionHeader."BWK Bin Assembly" := '';
                                    lrecHHTransactionHeader."BWK Item Assembly" := '';
                                    lrecHHTransactionHeader."BWK Location Assembly" := '';
                                    lrecHHTransactionHeader."BWK Quantity to Assembly" := 0;
                                    lrecHHTransactionHeader."BWK Remaining Qty Assembly" := 0;
                                    lrecHHTransactionHeader.Modify;
                                end;

                                CurrPage.Update();
                            end;
                    end else begin
                        if Confirm('คุณต้องการลบบรรทัดทั้งหมดที่เลือกใช่หรือไม่', false) then begin
                            lrecHHTransactionLine.CopyFilters(Rec);
                            CurrPage.SetSelectionFilter(Rec);
                            if Rec.FindFirst() then
                                Rec.DeleteAll(true);

                            Rec.CopyFilters(lrecHHTransactionLine);
                        end;
                    end;
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        TransHeader: Record "BWK HH Transaction Header";
    begin
        Clear(CanEdit);
        TransHeader.Get(Rec."BWK Document Type", Rec."BWK Document No.");
        if TransHeader."BWK Status" <> TransHeader."BWK Status"::Posted then
            CanEdit := true;
    end;

    var
        GRecHHTranHeader: Record "BWK HH Transaction Header";
        gbooEnable: Boolean;
        ShowPhysInventory: Boolean;
        EnableCalstock: Boolean;
        ShowClearConfirm: Boolean;
        ItemsNo: Code[20];
        LocationNo: Code[20];
        Quantity: Decimal;
        ItemDesc: Text;
        gScanBarcode: Text;
        CanEdit: Boolean;

    procedure ScanItemLot(pScanItem: Text)
    var
        ItemFind: Text;
        HHSetup: Record "BWK Handheld Setup";
        Lenght: Integer;
        Position: Integer;
        Separator: Integer;
        SeparatorSetup: Integer;
        QRItem: Text;
        QRLot: Text;
        QRSerial: Text;
        QRExpDate: Date;
        QuantityKG, QuantityG : Decimal;
        QRQuantity: Decimal;
        ExpDateTxt: Text;
        TextFind: Text;
        Date: Integer;
        Month: Integer;
        Year: Integer;
        ErrorText: Text;
        ItemCard: Record Item;
        ItemTrackingCode: Record "Item Tracking Code";
        lrecTransactionLine: Record "BWK HH Transaction Line";
        ItemReference: Record "Item Reference";
        LineNo: Integer;
        LotNo: Integer;
    begin
        HHSetup.Reset();
        HHSetup.Get;

        if HHSetup."BWK Scan Item In QR Code" then
            SeparatorSetup += 1;
        if HHSetup."BWK Scan Lot In QR Code" then
            SeparatorSetup += 1;
        if HHSetup."BWK Scan Serial In QR Code" then
            SeparatorSetup += 1;
        if HHSetup."BWK Scan Exp In QR Code" then
            SeparatorSetup += 1;

        LineNo := 0;
        lrecTransactionLine.Reset();
        lrecTransactionLine.SetFilter("BWK Document Type", '%1', Rec."BWK Document Type");
        lrecTransactionLine.SetFilter("BWK Document No.", '%1', Rec."BWK Document No.");
        If lrecTransactionLine.Find('+') then begin
            LineNo := lrecTransactionLine."BWK Line No.";
        end;

        ItemFind := pScanItem;
        // Lenght := StrLen(pScanItem);
        Separator := 0;
        if CopyStr(ItemFind, 1, 6) = 'Item :' then begin
            repeat
                if StrPos(ItemFind, Format(HHSetup."BWK Separator QR of Label")) > 0 then begin
                    Position := StrPos(ItemFind, Format(HHSetup."BWK Separator QR of Label"));

                    if Separator <= SeparatorSetup then begin
                        if Position <> 0 then
                            QRItem := CopyStr(ItemFind, 1, Position - 1);
                        if CopyStr(QRItem, 1, 6) = 'Item :' then begin
                            QRItem := CopyStr(QRItem, 7, StrLen(QRItem));
                            Separator += 1;
                            ItemFind := CopyStr(ItemFind, Position + 1, StrLen(ItemFind));
                            Position := StrPos(ItemFind, Format(HHSetup."BWK Separator QR of Label"));
                        end;
                        if Position <> 0 then
                            QRLot := CopyStr(ItemFind, 1, Position - 1);
                        if CopyStr(QRLot, 1, 5) = 'Lot :' then begin
                            QRLot := CopyStr(QRLot, 6, StrLen(QRLot));
                            Separator += 1;
                            ItemFind := CopyStr(ItemFind, Position + 1, StrLen(ItemFind));
                            Position := StrPos(ItemFind, Format(HHSetup."BWK Separator QR of Label"));
                        end;
                        // if Position <> 0 then
                        //     QRSerial := CopyStr(ItemFind, 1, Position - 1);
                        // if CopyStr(QRSerial, 1, 4) = 'SN :' then begin
                        //     QRSerial := CopyStr(QRSerial, 5, StrLen(QRSerial));
                        //     Separator += 1;
                        //     ItemFind := CopyStr(ItemFind, Position + 1, StrLen(ItemFind));
                        //     Position := StrPos(ItemFind, Format(HHSetup."BWK Separator QR of Label"));
                        // end;
                        if CopyStr(ItemFind, 1, 5) = 'EXP :' then begin
                            Evaluate(ItemFind, CopyStr(ItemFind, 6, StrLen(ItemFind)));
                            Evaluate(Date, CopyStr(ItemFind, 1, 2));
                            Evaluate(Month, CopyStr(ItemFind, 4, 2));
                            Evaluate(Year, CopyStr(ItemFind, 7, 4));
                            QRExpDate := DMY2Date(Date, Month, Year);

                            Separator += 1;
                            Position := StrPos(ItemFind, Format(HHSetup."BWK Separator QR of Label"));
                            ItemFind := '';
                        end;
                        ItemFind := '';
                    end;

                end else begin
                    Separator += 1;
                    if CopyStr(ItemFind, 1, 6) = 'Item :' then begin
                        QRItem := CopyStr(ItemFind, 7, StrLen(ItemFind));
                        Separator += 1;
                        ItemFind := '';
                    end;
                    if CopyStr(ItemFind, 1, 5) = 'Lot :' then begin
                        QRLot := CopyStr(ItemFind, 6, StrLen(ItemFind));
                        Separator += 1;
                        ItemFind := '';
                    end;
                    // if CopyStr(ItemFind, 1, 4) = 'SN :' then begin
                    //     QRSerial := CopyStr(ItemFind, 5, StrLen(ItemFind));
                    //     Separator += 1;
                    //     ItemFind := '';
                    // end;
                    if CopyStr(ItemFind, 1, 5) = 'EXP :' then begin
                        Evaluate(ItemFind, CopyStr(ItemFind, 6, StrLen(ItemFind)));
                        Evaluate(Date, CopyStr(ItemFind, 1, 2));
                        Evaluate(Month, CopyStr(ItemFind, 4, 5));
                        Evaluate(Year, CopyStr(ItemFind, 7, 10));
                        QRExpDate := DMY2Date(Date, Month, Year);
                        Separator += 1;
                        Position := StrPos(ItemFind, Format(HHSetup."BWK Separator QR of Label"));
                        ItemFind := '';
                    end;
                    if ItemFind <> '' then
                        Error('QR Code ข้อมูลไม่ถูกต้อง');
                end;
            until ItemFind = '';
        end
        else begin
            // Item
            QRItem := CopyStr(ItemFind, 1, 7);

            //Lot
            QRLot := CopyStr(ItemFind, 8, 7);

            // Quantity
            Evaluate(QuantityKG, CopyStr(ItemFind, 15, 2));
            Evaluate(QuantityG, CopyStr(ItemFind, 17, 3));

            QRQuantity := QuantityKG + (QuantityG / 1000);

            //EXP Date
            Evaluate(ItemFind, CopyStr(ItemFind, 20, 6));
            Evaluate(Date, CopyStr(ItemFind, 1, 2));
            Evaluate(Month, CopyStr(ItemFind, 3, 2));
            Evaluate(Year, CopyStr(ItemFind, 5, 2));
            Year += 2000;

            QRExpDate := DMY2Date(Date, Month, Year);
        end;

        ItemCard.Reset();
        if ItemCard.Get(QRItem) then begin
            if ItemCard."Item Tracking Code" <> '' then begin
                ItemTrackingCode.Reset();
                ItemTrackingCode.Get(ItemCard."Item Tracking Code");
                Rec.Validate("BWK Line No.", LineNo + 10000);
                Rec.Validate("BWK Journal Type", Rec."BWK Journal Type"::"Positive Adjmt.");
                Rec.Validate("BWK Item No.", ItemCard."No.");
                Rec.Validate("BWK Item Tracking Code", ItemCard."Item Tracking Code");
                Rec.Validate("BWK Quantity", QRQuantity);
                Rec.Insert();
                if QRExpDate <> 0D then begin
                    Rec.Validate("BWK Exp Date", QRExpDate);
                end;
            end else
                Clear(ItemTrackingCode);
        end;

        if HHSetup."BWK Scan Item In QR Code" then begin
            if QRItem = '' then
                ErrorText := 'QR Code ไม่ถูกต้องไม่มี Item';
        end;

        if ErrorText <> '' then
            Error(ErrorText);
        ScanItemorItemLot(QRItem, QRLot, QRSerial, QRExpDate, true, QRQuantity);
    end;

    procedure ScanItemorItemLot(var p_Item: Text; var p_Lot: Text; var p_Serial: Text; p_ExpDate: Date; p_itemTrackingOnly: Boolean; p_Quantity: Decimal)
    var
        TransactionLineLot: Record "BWK HH Transaction Line Lot";
        SumTransactionLineLot: Record "BWK HH Transaction Line Lot";
        lrecTransactionLine: Record "BWK HH Transaction Line";
        ItemReference: Record "Item Reference";
        LineNo: Integer;
        lrecItem: Record Item;
        ItemFind: Text;
        LrecLocation: Record Location;
        TransactionHeader: Record "BWK HH Transaction Header";
        ItemLedg: Record "Item Ledger Entry";
    begin
        ItemFind := p_Item;
        //##- หา Item No. --------------------------------------------
        ItemReference.Reset();
        ItemReference.SetFilter("Reference No.", '%1', p_Item);
        If ItemReference.Find('-') then
            ItemFind := ItemReference."Item No.";
        //##----------------------------------------------------------

        CASE Rec."BWK Document Type" OF
            Rec."BWK Document Type"::"Assembly Order": // เพิ่มเงื่อนไข 
                begin
                    if p_itemTrackingOnly then begin
                        if (Rec."BWK Document Type" = Rec."BWK Document Type"::"Assembly Order") then begin
                            if not TransactionHeader.Get(Rec."BWK Document Type", Rec."BWK Document No.") then
                                TransactionHeader.Init();

                            // เพิ่มการแจ้งเตือน Error กรณี Scan Lot เดิมซ้ำ
                            if p_Lot <> '' then begin
                                TransactionLineLot.Reset();
                                TransactionLineLot.SetFilter("BWK Lot No.", '%1', p_Lot);
                                TransactionLineLot.SetFilter("BWK Item No.", '%1', p_Item);
                                if TransactionLineLot.FindFirst() then begin
                                    Error(StrSubstNo('Cannot scan due to duplicate LOT : %1 usage. Please check again.', p_Lot));
                                end;

                                ItemLedg.Reset();
                                ItemLedg.SetFilter("Item No.", '%1', p_Item);
                                ItemLedg.SetFilter("Lot No.", '%1', p_Lot);
                                if ItemLedg.FindFirst() then
                                    Error(StrSubstNo('Cannot scan due to duplicate LOT : %1 usage. Please check again.', p_Lot));

                            end;

                            TransactionLineLot.Init();
                            TransactionLineLot.Validate("BWK Document Type", Rec."BWK Document Type");
                            TransactionLineLot.Validate("BWK Document No.", Rec."BWK Document No.");
                            TransactionLineLot.Validate("BWK Line No.", Rec."BWK Line No.");
                            TransactionLineLot.Validate("BWK Item No.", Rec."BWK Item No.");
                            TransactionLineLot.Validate("BWK Location Code", TransactionHeader."BWK Location Code");
                            TransactionLineLot.Validate("BWK Quantity", p_Quantity);
                            if p_Lot <> '' then
                                TransactionLineLot.Validate("BWK Lot No.", p_Lot);
                            if p_Serial <> '' then
                                TransactionLineLot.Validate("BWK Serial No.", p_Serial);
                            if p_ExpDate <> 0D then
                                TransactionLineLot.Validate("BWK Expire Date", p_ExpDate);

                            TransactionLineLot.Insert(true);

                            Rec.Validate("BWK Location Code", TransactionHeader."BWK Location Code");
                            Rec.Modify();
                        end;
                    end;
                end
        end;
    END;

    local procedure UpdateItemLot(ItemTracking: Record "BWK HH Transaction Line Lot"; Exp_Date: Date; Quantity: Decimal)
    var
        TransactionLineLot: Record "BWK HH Transaction Line Lot";
        SumTransactionLineLot: Record "BWK HH Transaction Line Lot";
        lrecTransactionLine: Record "BWK HH Transaction Line";
        ItemReference: Record "Item Reference";
        LineNo: Integer;
        lrecItem: Record Item;
        ItemFind: Text;
        LrecLocation: Record Location;
        TransactionHeader: Record "BWK HH Transaction Header";
    begin

        CASE Rec."BWK Document Type" OF
            Rec."BWK Document Type"::"Assembly Order": // เพิ่มเงื่อนไข 
                begin
                    if (Rec."BWK Document Type" = Rec."BWK Document Type"::"Assembly Order") then begin

                        TransactionLineLot.Reset();
                        TransactionLineLot.SetFilter("BWK Document Type", '%1', ItemTracking."BWK Document Type");
                        TransactionLineLot.SetFilter("BWK Document No.", '%1', ItemTracking."BWK Document No.");
                        TransactionLineLot.SetFilter("BWK Line No.", '%1', ItemTracking."BWK Line No.");
                        if ((ItemTracking."BWK Lot No." <> '')) then
                            TransactionLineLot.SetFilter("BWK Lot No.", '%1', ItemTracking."BWK Lot No.");

                        if TransactionLineLot.FindFirst() then begin
                            TransactionLineLot.Validate("BWK Quantity", Quantity);
                            if Exp_Date <> 0D then
                                TransactionLineLot.Validate("BWK Expire Date", Exp_Date);

                            TransactionLineLot.Modify(true);
                        end;
                    end;
                end
        end;
    END;
}