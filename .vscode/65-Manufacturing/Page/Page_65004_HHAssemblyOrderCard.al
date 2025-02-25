page 65004 "NXT - HH Assembly Order Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "BWK HH Transaction Header";
    InsertAllowed = false;
    ModifyAllowed = true;
    DeleteAllowed = false;
    RefreshOnActivate = true;
    Caption = 'Hanheld - Assembly Order Card (Bigwork)';

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("BWK No."; Rec."BWK No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("BWK Order No."; Rec."BWK Order No.")
                {
                    Caption = 'Document No.';
                    ApplicationArea = All;
                    ExtendedDatatype = Barcode;
                    trigger OnValidate()
                    var
                        myInt: Integer;
                    begin
                        InsertPositive(Rec."BWK Order No.");
                        InsertNegative(Rec."BWK Order No.");
                        Rec.Modify();
                    end;
                }
                field(ScanItemNo; ScanItemNo)
                {
                    ApplicationArea = All;
                    ExtendedDatatype = Barcode;
                    Caption = 'Item No.';

                    trigger OnValidate()
                    begin
                        ScanItemLot(ScanItemNo);
                        ScanItemNo := '';
                        CurrPage.Update();
                    end;
                }

                field("BWK Unit Cost"; Rec."BWK Unit Cost")
                {
                    ApplicationArea = All;
                    Editable = false;
                    Visible = false;
                }

                field("BWK Status"; Rec."BWK Status")
                {
                    ApplicationArea = All;
                }
            }
            part("NXT HH Assembly Order Subform"; "NXT HH Assembly Order Subform")
            {
                ApplicationArea = all;
                SubPageView = sorting("BWK Document Type", "BWK Document No.", "BWK Line No.");
                SubPageLink = "BWK Document Type" = field("BWK Document Type"), "BWK Document No." = field("BWK No.");
                UpdatePropagation = Both;
                Caption = 'Lines';
            }
        }

    }

    actions
    {
        area(Processing)
        {
            action(Post)
            {
                Caption = 'Post';
                Image = Post;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    ItemJnlLines: Record "Item Journal Line";
                    TransLines: Record "BWK HH Transaction Line";
                    DocNo: Code[20];
                    NoSeriesMgt: Codeunit "No. Series";
                    LinesNo: Integer;
                    lrecItemJournalBatch: Record "Item Journal Batch";
                begin
                    if not Confirm('คุณต้องการที่จะ Post รายการใช่หรือไม่ !') then
                        exit;

                    HHSetup.Get();
                    HHSetup.TestField("BWK HH Item Journal Batch Name");
                    HHSetup.TestField("BWK HH Item Jnl.Template Name");
                    // CheckQuantity();

                    If Not lrecItemJournalBatch.Get(HHSetup."BWK HH Item Jnl.Template Name", HHSetup."BWK HH Item Journal Batch Name") then
                        Error('Not found Template & Batch!');

                    PostedJnl();
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Clear(CanEdit);
        if Rec."BWK Status" <> Rec."BWK Status"::Posted then
            CanEdit := true;
    end;

    var
        gScanBarcode: Text;
        ScanItemNo: Text;
        Qty: Decimal;
        CanEdit: Boolean;
        HHSetup: Record "BWK Handheld Setup";
        TransEntry: Record "BWK HH Transaction Entry Temp";

    procedure InsertNegative(DocNo: Code[20])
    var
        AssemblyLines: Record "Assembly Line";
        TransLines: Record "BWK HH Transaction Line";
        LinesNo: Integer;
        TransactionLineLot: Record "BWK HH Transaction Line Lot";
        Items: Record Item;
    begin
        AssemblyLines.Reset();
        AssemblyLines.SetFilter("Document Type", '%1', AssemblyLines."Document Type"::Order);
        AssemblyLines.SetFilter("Document No.", '%1', DocNo);
        if AssemblyLines.FindFirst() then begin
            repeat
                TransLines.Reset();
                TransLines.SetRange("BWK Document Type", Rec."BWK Document Type");
                TransLines.SetRange("BWK Document No.", Rec."BWK No.");
                if TransLines.FindLast() then begin
                    TransLines.Init();
                    TransLines.Validate("BWK Document Type", Rec."BWK Document Type");
                    TransLines.Validate("BWK Document No.", Rec."BWK No.");
                    TransLines.Validate("BWK Line No.", TransLines."BWK Line No." + 10000);
                    TransLines.Validate("BWK Journal Type", TransLines."BWK Journal Type"::"Negative Adjmt.");
                    TransLines.Validate("BWK Item No.", AssemblyLines."No.");
                    TransLines.Validate("BWK Unit", AssemblyLines."Unit of Measure Code");
                    TransLines.Validate("BWK Location Code", AssemblyLines."Location Code");
                    TransLines.Validate("BWK Bin Code", AssemblyLines."Bin Code");
                    TransLines.Validate("BWK Unit Cost", AssemblyLines."Unit Cost");
                    TransLines.Insert();
                end;
            until AssemblyLines.Next = 0;
        end;
    end;

    procedure InsertPositive(DocNo: Code[20])
    var
        AssemblyHeader: Record "Assembly Header";
        TransLines: Record "BWK HH Transaction Line";
        LinesNo: Integer;
        TransactionLineLot: Record "BWK HH Transaction Line Lot";
        Items: Record Item;
        ItemTrackingCode: Record "Item Tracking Code";
    begin
        AssemblyHeader.Reset();
        AssemblyHeader.SetFilter("Document Type", '%1', AssemblyHeader."Document Type"::Order);
        AssemblyHeader.SetFilter("No.", '%1', DocNo);
        if AssemblyHeader.FindSet() then begin
            // AssemblyHeader.TestField(Status, AssemblyHeader.Status::Released);

            TransLines.Reset();
            TransLines.SetRange("BWK Document Type", Rec."BWK Document Type");
            TransLines.SetRange("BWK Document No.", Rec."BWK No.");
            if TransLines.FindLast() then begin
                TransLines.Init();
                TransLines.Validate("BWK Document Type", Rec."BWK Document Type");
                TransLines.Validate("BWK Document No.", Rec."BWK No.");
                TransLines.Validate("BWK Line No.", TransLines."BWK Line No." + 10000);
                TransLines.Validate("BWK Journal Type", TransLines."BWK Journal Type"::"Positive Adjmt.");
                TransLines.Validate("BWK Item No.", AssemblyHeader."Item No.");
                TransLines.Validate("BWK Unit", AssemblyHeader."Unit of Measure Code");
                TransLines.Validate("BWK Location Code", AssemblyHeader."Location Code");
                TransLines.Validate("BWK Bin Code", AssemblyHeader."Bin Code");
                TransLines.Validate("BWK Unit Cost", AssemblyHeader."Unit Cost");
                TransLines.Insert();
            end
            else begin
                TransLines.Init();
                TransLines.Validate("BWK Document Type", Rec."BWK Document Type");
                TransLines.Validate("BWK Document No.", Rec."BWK No.");
                TransLines.Validate("BWK Line No.", 10000);
                TransLines.Validate("BWK Journal Type", TransLines."BWK Journal Type"::"Positive Adjmt.");
                TransLines.Validate("BWK Item No.", AssemblyHeader."Item No.");
                TransLines.Validate("BWK Unit", AssemblyHeader."Unit of Measure Code");
                TransLines.Validate("BWK Location Code", AssemblyHeader."Location Code");
                TransLines.Validate("BWK Bin Code", AssemblyHeader."Bin Code");
                TransLines.Validate("BWK Unit Cost", AssemblyHeader."Unit Cost");
                TransLines.Insert();
            end;

            Items.Reset();
            if Items.Get(AssemblyHeader."Item No.") then begin
                if Items."Item Tracking Code" <> '' then begin
                    ItemTrackingCode.Reset();
                    ItemTrackingCode.Get(Items."Item Tracking Code");
                    TransLines.Validate("BWK Item Tracking Code", Items."Item Tracking Code");
                    TransLines.Modify();
                end;
            end;
        end;
    end;

    procedure PostedJnl()
    var
        ItemJnl: Record "Item Journal Line";
        HHSetup: Record "BWK Handheld Setup";
        TransHeader: Record "BWK HH Transaction Header";
    begin
        Rec."BWK Status" := Rec."BWK Status"::Posted;
        Rec.Modify();
        PostedDocument(Rec);
    end;

    procedure PostedDocument(TransferHeader: Record "BWK HH Transaction Header")
    var
        PostedTransHeader: Record "BWK HH Tran. Header Posted";
        PostedTransLines: Record "BWK HH Tran. Line Posted";
        TransLines: Record "BWK HH Transaction Line";
        AssemblyLines: Record "Assembly Line";
        AssemblyHeader: Record "Assembly Header";
    begin
        PostedTransHeader.Reset();
        PostedTransHeader.SetFilter("BWK Document Type", '%1', TransferHeader."BWK Document Type");
        PostedTransHeader.SetFilter("BWK No.", '%1', TransferHeader."BWK No.");
        if not PostedTransHeader.FindFirst() then begin
            PostedTransHeader.Init();
            PostedTransHeader.TransferFields(TransferHeader);
            PostedTransHeader.Insert(true);

            TransLines.Reset();
            TransLines.SetFilter("BWK Document Type", '%1', TransferHeader."BWK Document Type");
            TransLines.SetFilter("BWK Document No.", '%1', TransferHeader."BWK No.");
            if TransLines.FindFirst() then begin
                // AssemblyHeader.Reset();
                // AssemblyHeader.SetRange("Document Type", AssemblyHeader."Document Type"::Order);
                // AssemblyHeader.SetRange("No.", Rec."BWK Order No.");
                // if AssemblyHeader.FindSet() then begin
                //     AssemblyHeader.Validate(Status, AssemblyHeader.Status::Open);
                //     AssemblyHeader.Modify(true);
                // end;

                repeat
                    UpdateAssemblyOrderHeader(TransLines);

                    //Insert Quantity Lines -----------------------------------------------------------------
                    AssemblyLines.Reset();
                    AssemblyLines.SetRange("Document Type", AssemblyLines."Document Type"::Order);
                    AssemblyLines.SetRange("Document No.", Rec."BWK Order No.");
                    AssemblyLines.SetRange("No.", TransLines."BWK Item No.");
                    if AssemblyLines.FindFirst() then
                        UpdateAssemblyOrderLines(AssemblyLines, TransLines);
                    //Insert Quantity Lines -----------------------------------------------------------------

                    PostedTransLines.Init();
                    PostedTransLines.TransferFields(TransLines);
                    PostedTransLines.Insert(true);

                    PostedTransLines.Validate("BWK Exp Date", TransLines."BWK Exp Date");
                    PostedTransLines.Modify(true);
                until TransLines.Next = 0;

                // AssemblyHeader.Reset();
                // AssemblyHeader.SetRange("Document Type", AssemblyHeader."Document Type"::Order);
                // AssemblyHeader.SetRange("No.", Rec."BWK Order No.");
                // if AssemblyHeader.FindSet() then begin
                //     AssemblyHeader.Validate(Status, AssemblyHeader.Status::Released);
                //     AssemblyHeader.Modify(true);
                // end;
            end;
            TransferHeader.Delete(true);
        end;
    end;

    procedure CheckQuantity()
    var
        TransLines: Record "BWK HH Transaction Line";
        PositiveQTY: Decimal;
        NegativeQTY: Decimal;
    begin
        TransLines.Reset();
        TransLines.SetFilter("BWK Document Type", '%1', Rec."BWK Document Type");
        TransLines.SetFilter("BWK Document No.", '%1', Rec."BWK No.");
        TransLines.SetFilter("BWK Journal Type", '%1', TransLines."BWK Journal Type"::"Positive Adjmt.");
        if TransLines.FindFirst() then begin
            TransLines.CalcSums("BWK Quantity");
            PositiveQTY := TransLines."BWK Quantity";
        end;

        TransLines.Reset();
        TransLines.SetFilter("BWK Document Type", '%1', Rec."BWK Document Type");
        TransLines.SetFilter("BWK Document No.", '%1', Rec."BWK No.");
        TransLines.SetFilter("BWK Journal Type", '%1', TransLines."BWK Journal Type"::"Negative Adjmt.");
        if TransLines.FindFirst() then begin
            TransLines.CalcSums("BWK Quantity");
            NegativeQTY := TransLines."BWK Quantity";
        end;

        if PositiveQTY > NegativeQTY then
            Error('Positive quantity must not be greater than Negative quantity. !');
    end;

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
        lrecTransactionLine.SetFilter("BWK Document No.", '%1', Rec."BWK No.");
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
                lrecTransactionLine.Reset();
                lrecTransactionLine.SetFilter("BWK Document Type", '%1', Rec."BWK Document Type");
                lrecTransactionLine.SetFilter("BWK Document No.", '%1', Rec."BWK No.");
                lrecTransactionLine.SetFilter("BWK Item No.", '%1', QRItem);
                if lrecTransactionLine.FindFirst() then begin
                    case lrecTransactionLine."BWK Journal Type" of
                        lrecTransactionLine."BWK Journal Type"::"Negative Adjmt.":
                            begin
                                lrecTransactionLine.Validate("BWK Item Tracking Code", ItemCard."Item Tracking Code");
                                QRQuantity := GetQuantityFromItemLot(lrecTransactionLine."BWK Item No.", lrecTransactionLine."BWK Location Code", QRLot);
                                lrecTransactionLine.Validate("BWK Quantity", QRQuantity);
                                // lrecTransactionLine.Insert();
                                if QRExpDate <> 0D then begin
                                    lrecTransactionLine.Validate("BWK Exp Date", QRExpDate);
                                end;
                                lrecTransactionLine.Modify();
                            end;
                        lrecTransactionLine."BWK Journal Type"::"Positive Adjmt.":
                            begin
                                lrecTransactionLine.Validate("BWK Item Tracking Code", ItemCard."Item Tracking Code");
                                lrecTransactionLine.Validate("BWK Quantity", QRQuantity);
                                // lrecTransactionLine.Insert();
                                if QRExpDate <> 0D then begin
                                    lrecTransactionLine.Validate("BWK Exp Date", QRExpDate);
                                end;
                                lrecTransactionLine.Modify();
                            end;
                    end;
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
        lBinCode: Code[20];
        Quantity: Decimal;
    begin
        ItemFind := p_Item;
        //##- หา Item No. --------------------------------------------
        ItemReference.Reset();
        ItemReference.SetFilter("Reference No.", '%1', p_Item);
        If ItemReference.Find('-') then
            ItemFind := ItemReference."Item No.";
        //##----------------------------------------------------------

        CASE Rec."BWK Document Type" OF
            Rec."BWK Document Type"::"Assembly Order":
                begin
                    if p_itemTrackingOnly then begin
                        lrecTransactionLine.Reset();
                        lrecTransactionLine.SetFilter("BWK Document Type", '%1', Rec."BWK Document Type");
                        lrecTransactionLine.SetFilter("BWK Document No.", '%1', Rec."BWK No.");
                        lrecTransactionLine.SetFilter("BWK Item No.", '%1', p_Item);
                        if lrecTransactionLine.FindFirst() then begin
                            case lrecTransactionLine."BWK Journal Type" of
                                lrecTransactionLine."BWK Journal Type"::"Negative Adjmt.":
                                    begin
                                        if not lrecItem.Get(ItemFind) then
                                            Error(StrSubstNo('Item : %1 Not found in Master Item', ItemFind));

                                        if lrecItem."Item Tracking Code" <> '' then begin
                                            Clear(lBinCode);

                                            lrecTransactionLine.TestField("BWK Item No.");
                                            lrecTransactionLine.TestField("BWK Location Code");
                                            if p_Lot = '' then
                                                Error(StrSubstNo('Lot No must be Value. Please input Lot NO.'));

                                            Quantity := GetQuantityFromItemLot(lrecTransactionLine."BWK Item No.", lrecTransactionLine."BWK Location Code", p_Lot);

                                            if Quantity <= 0 then
                                                Error(StrSubstNo('Quantity must be more than 0. Please Input Quantity!'));

                                            lBinCode := GetBinCodeWarehouseEntry(lrecTransactionLine."BWK Item No.", lrecTransactionLine."BWK Location Code",
                                                                                                p_Lot, Quantity);

                                            lrecTransactionLine.Validate("BWK Bin Code", lBinCode);

                                            if lrecTransactionLine."BWK Location Code" <> '' then begin
                                                if LrecLocation.BinMandatory(lrecTransactionLine."BWK Location Code") then begin
                                                    if ((lrecTransactionLine."BWK Bin Code" = '')) then
                                                        Error('Bin is not empty in Location %1', lrecTransactionLine."BWK Location Code");
                                                end;
                                            end;

                                            if p_Lot <> '' then begin
                                                TransactionLineLot.Reset();
                                                TransactionLineLot.SetFilter("BWK Lot No.", '%1', p_Lot);
                                                TransactionLineLot.SetFilter("BWK Item No.", '%1', p_Item);
                                                if TransactionLineLot.FindFirst() then begin
                                                    Error(StrSubstNo('Cannot scan due to duplicate LOT : %1 usage. Please check again.', p_Lot));
                                                end;
                                            end;

                                            TransactionLineLot.Init();
                                            TransactionLineLot.Validate("BWK Document Type", lrecTransactionLine."BWK Document Type");
                                            TransactionLineLot.Validate("BWK Document No.", lrecTransactionLine."BWK Document No.");
                                            TransactionLineLot.Validate("BWK Line No.", lrecTransactionLine."BWK Line No.");
                                            TransactionLineLot.Validate("BWK Item No.", lrecTransactionLine."BWK Item No.");
                                            TransactionLineLot.Validate("BWK Location Code", lrecTransactionLine."BWK Location Code");
                                            TransactionLineLot.Validate("BWK Quantity", Quantity);
                                            TransactionLineLot.Validate("BWK Bin Code", lBinCode);
                                            if p_Lot <> '' then
                                                TransactionLineLot.Validate("BWK Lot No.", p_Lot);
                                            if p_Serial <> '' then
                                                TransactionLineLot.Validate("BWK Serial No.", p_Serial);
                                            if p_ExpDate <> 0D then
                                                TransactionLineLot.Validate("BWK Expire Date", p_ExpDate);

                                            TransactionLineLot.Insert(true);

                                            Rec.Modify();
                                        end
                                        else begin
                                            lrecTransactionLine.Validate("BWK Quantity", p_Quantity);
                                            lrecTransactionLine.Modify(true);
                                        end;
                                    end;
                                lrecTransactionLine."BWK Journal Type"::"Positive Adjmt.":
                                    begin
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
                                        TransactionLineLot.Validate("BWK Document Type", lrecTransactionLine."BWK Document Type");
                                        TransactionLineLot.Validate("BWK Document No.", lrecTransactionLine."BWK Document No.");
                                        TransactionLineLot.Validate("BWK Line No.", lrecTransactionLine."BWK Line No.");
                                        TransactionLineLot.Validate("BWK Item No.", lrecTransactionLine."BWK Item No.");
                                        TransactionLineLot.Validate("BWK Location Code", lrecTransactionLine."BWK Location Code");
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

                            TransactionLineLot.Reset();
                            TransactionLineLot.SetFilter("BWK Document Type", '%1', lrecTransactionLine."BWK Document Type");
                            TransactionLineLot.SetFilter("BWK Document No.", '%1', lrecTransactionLine."BWK Document No.");
                            TransactionLineLot.SetFilter("BWK Line No.", '%1', lrecTransactionLine."BWK Line No.");
                            TransactionLineLot.SetFilter("BWK Item No.", '%1', lrecTransactionLine."BWK Item No.");
                            if TransactionLineLot.FindSet() then begin
                                TransactionLineLot.CalcSums("BWK Quantity");
                                lrecTransactionLine."BWK Quantity" := TransactionLineLot."BWK Quantity";
                                lrecTransactionLine.Modify();
                            end;
                        end;
                    end;
                end
        end;
    end;

    procedure GetQuantityFromItemLot(ItemNo: Code[20]; Location: Code[20]; Lot: Code[50]): Decimal
    var
        lrecItemLedgerEntry: Record "Item Ledger Entry";

    begin
        lrecItemLedgerEntry.Reset();
        lrecItemLedgerEntry.SetFilter("Item No.", '%1', ItemNo);
        lrecItemLedgerEntry.SetFilter("Lot No.", '%1', Lot);
        lrecItemLedgerEntry.SetFilter("Location Code", '%1', Location);
        lrecItemLedgerEntry.SetFilter("Remaining Quantity", '<>%1', 0);
        // รวมค่า Quantity ทั้งหมดตามกลุ่ม
        if lrecItemLedgerEntry.FindFirst() then begin
            if lrecItemLedgerEntry.Count > 1 then
                Error(StrSubstNo('Lot No. : %1 Has more than 1 Lines in item ledger entry!', lrecItemLedgerEntry."Lot No."))
            else
                exit(lrecItemLedgerEntry."Remaining Quantity");
        end
        else begin
            lrecItemLedgerEntry.Reset();
            lrecItemLedgerEntry.SetFilter("Item No.", '%1', ItemNo);
            lrecItemLedgerEntry.SetFilter("Lot No.", '%1', Lot);
            lrecItemLedgerEntry.SetFilter("Location Code", '%1', Location);
            // lrecItemLedgerEntry.SetFilter("Remaining Quantity", '%1', 0);
            if lrecItemLedgerEntry.FindLast() then begin
                Error(StrSubstNo('Remainig = %1 ใช้กับ Document No. : %2', lrecItemLedgerEntry."Remaining Quantity", lrecItemLedgerEntry."Document No."));
            end;
            // exit(0);
        end;
    end;

    procedure GetBinCodeWarehouseEntry(ItemNo: Code[20]; Location: Code[20]; Lot: Code[50]; Qty: Decimal): Code[20]
    var
        WarehouseEntFilter: Record "Warehouse Entry";
        TransEntry: Record "BWK HH Transaction Entry Temp" temporary;
        Entry: Integer;
    begin
        Clear(Entry);
        TransEntry.DeleteAll();
        WarehouseEntFilter.Reset();
        WarehouseEntFilter.SetFilter("Item No.", '%1', ItemNo);
        WarehouseEntFilter.SetFilter("Lot No.", '%1', Lot);
        WarehouseEntFilter.SetFilter("Location Code", '%1', Location);
        // รวมค่า Quantity ทั้งหมดตามกลุ่ม
        if WarehouseEntFilter.FindFirst() then begin
            repeat
                // ตรวจสอบว่ามีข้อมูลเดิมอยู่ใน TransEntry หรือไม่
                TransEntry.Reset();
                TransEntry.SetRange("Item No.", WarehouseEntFilter."Item No.");
                TransEntry.SetRange("Lot No.", WarehouseEntFilter."Lot No.");
                TransEntry.SetRange("Location Code", WarehouseEntFilter."Location Code");
                TransEntry.SetRange("Bin Code", WarehouseEntFilter."Bin Code");

                if TransEntry.FindFirst() then begin
                    // ถ้ามีบรรทัดเดิมอยู่แล้ว ให้ Update ค่า Quantity
                    TransEntry.Quantity += WarehouseEntFilter.Quantity;
                    TransEntry.Modify();
                end else begin
                    // ถ้ายังไม่มีข้อมูล ให้ Insert บรรทัดใหม่
                    Entry += 1;
                    TransEntry.Init();
                    TransEntry.Validate("Entry No.", Entry);
                    TransEntry.Validate("Document No.", WarehouseEntFilter."Source No.");
                    TransEntry.Validate("Item No.", WarehouseEntFilter."Item No.");
                    TransEntry.Validate("Location Code", WarehouseEntFilter."Location Code");
                    TransEntry.Validate("Lot No.", WarehouseEntFilter."Lot No.");
                    TransEntry.Validate("Bin Code", WarehouseEntFilter."Bin Code");
                    TransEntry.Validate(Quantity, WarehouseEntFilter.Quantity);
                    TransEntry.Validate("Expiration Date", WarehouseEntFilter."Expiration Date");
                    TransEntry.Insert();
                end;
            until WarehouseEntFilter.Next = 0;
        end;

        TransEntry.Reset();
        TransEntry.SetFilter(Quantity, '>=%1', Qty);
        if TransEntry.FindFirst() then
            exit(TransEntry."Bin Code")
        else
            exit('');
    end;

    procedure UpdateAssemblyOrderHeader(lrecTransLines: Record "BWK HH Transaction Line")
    var
        AssemblyLines: Record "Assembly Line";
        AssemblyHeader: Record "Assembly Header";
        lrecResevationEnt: Record "Reservation Entry";
        lrecTransLineLot: Record "BWK HH Transaction Line Lot";
        EntryNo: Integer;
        Quantity: Decimal;
    begin
        AssemblyHeader.Reset();
        AssemblyHeader.SetRange("Document Type", AssemblyHeader."Document Type"::Order);
        AssemblyHeader.SetRange("No.", Rec."BWK Order No.");
        AssemblyHeader.SetRange("Item No.", lrecTransLines."BWK Item No.");
        if AssemblyHeader.FindSet() then begin

            // Insert Lot Header --------------------------------------------------------------------
            lrecTransLineLot.Reset();
            lrecTransLineLot.SetRange("BWK Document Type", lrecTransLines."BWK Document Type");
            lrecTransLineLot.SetRange("BWK Document No.", lrecTransLines."BWK Document No.");
            lrecTransLineLot.SetRange("BWK Line No.", lrecTransLines."BWK Line No.");
            // lrecTransLineLot.SetRange("BWK Item No.", lrecTransLines."BWK Item No.");
            if lrecTransLineLot.FindSet() then begin
                EntryNo := 1;

                // ลบ LOT ที่มีทั้งหมดออกก่อน
                lrecResevationEnt.Reset();
                lrecResevationEnt.SetRange("Source ID", Rec."BWK Order No.");
                lrecResevationEnt.SetRange("Item No.", AssemblyHeader."Item No.");
                lrecResevationEnt.SetRange("Source Type", 900);
                lrecResevationEnt.SetRange("Source Subtype", 1);
                if lrecResevationEnt.FindSet() then begin
                    repeat
                        lrecResevationEnt.Delete(true);
                    until lrecResevationEnt.Next = 0;
                end;
                // ------------------------

                AssemblyHeader.Validate(Quantity, lrecTransLines."BWK Quantity");
                AssemblyHeader.Modify(true);

                case lrecTransLines."BWK Journal Type" of
                    lrecTransLines."BWK Journal Type"::"Positive Adjmt.":
                        begin
                            repeat
                                lrecResevationEnt.Reset();
                                if lrecResevationEnt.FindLast() then
                                    EntryNo := lrecResevationEnt."Entry No.";

                                lrecResevationEnt.Init();
                                lrecResevationEnt.Validate("Entry No.", EntryNo + 1);
                                lrecResevationEnt.Validate("Source ID", AssemblyHeader."No.");
                                lrecResevationEnt.Validate("Item No.", AssemblyHeader."Item No.");
                                lrecResevationEnt.Validate("Location Code", lrecTransLines."BWK Location Code");
                                lrecResevationEnt.Validate("Source Type", 900);
                                lrecResevationEnt.Validate("Source Subtype", 1);
                                lrecResevationEnt.Validate("Lot No.", lrecTransLineLot."BWK Lot No.");
                                lrecResevationEnt.Validate("Quantity (Base)", lrecTransLineLot."BWK Quantity");
                                lrecResevationEnt.Validate("Expiration Date", lrecTransLineLot."BWK Expire Date");
                                lrecResevationEnt.Validate("Reservation Status", lrecResevationEnt."Reservation Status"::Prospect);
                                lrecResevationEnt.Validate("Creation Date", Today);
                                lrecResevationEnt.Validate(Positive, true);
                                lrecResevationEnt.Insert(true);

                            until lrecTransLineLot.Next = 0;
                        end;
                end;
            end;
            // Insert Lot Header --------------------------------------------------------------------
        end;

    end;

    procedure UpdateAssemblyOrderLines(AssemblyLines: Record "Assembly Line"; lrecTransLines: Record "BWK HH Transaction Line")
    var
        lrecResevationEnt: Record "Reservation Entry";
        lrecTransLineLot: Record "BWK HH Transaction Line Lot";
        EntryNo: Integer;
        Quantity: Decimal;
    begin
        if lrecTransLines."BWK Quantity" > 0 then begin
            AssemblyLines.Validate("NXT Material Weight(Kg)", lrecTransLines."BWK Quantity");
            AssemblyLines.Modify(true);
        end;

        lrecTransLineLot.Reset();
        lrecTransLineLot.SetRange("BWK Document Type", lrecTransLines."BWK Document Type");
        lrecTransLineLot.SetRange("BWK Document No.", lrecTransLines."BWK Document No.");
        lrecTransLineLot.SetRange("BWK Line No.", lrecTransLines."BWK Line No.");
        lrecTransLineLot.SetRange("BWK Item No.", lrecTransLines."BWK Item No.");
        if lrecTransLineLot.FindSet() then begin
            EntryNo := 1;

            // ลบ LOT ที่มีทั้งหมดออกก่อน
            lrecResevationEnt.Reset();
            lrecResevationEnt.SetRange("Item No.", AssemblyLines."No.");
            lrecResevationEnt.SetRange("Source Ref. No.", AssemblyLines."Line No.");
            lrecResevationEnt.SetRange("Source ID", AssemblyLines."Document No.");
            lrecResevationEnt.SetRange("Source Type", 901);
            lrecResevationEnt.SetRange("Source Subtype", 1);
            if lrecResevationEnt.FindSet() then begin
                repeat
                    lrecResevationEnt.Delete(true);
                until lrecResevationEnt.Next = 0;
            end;
            // ------------------------

            case lrecTransLines."BWK Journal Type" of
                lrecTransLines."BWK Journal Type"::"Negative Adjmt.":
                    begin
                        repeat
                            lrecResevationEnt.Reset();
                            if lrecResevationEnt.FindLast() then
                                EntryNo := lrecResevationEnt."Entry No.";

                            lrecResevationEnt.Init();
                            lrecResevationEnt.Validate("Entry No.", EntryNo + 1);
                            lrecResevationEnt.Validate("Source ID", AssemblyLines."Document No.");
                            lrecResevationEnt.Validate("Reservation Status", lrecResevationEnt."Reservation Status"::Prospect);
                            lrecResevationEnt.Validate("Source Ref. No.", AssemblyLines."Line No.");
                            lrecResevationEnt.Validate("Item No.", AssemblyLines."No.");
                            lrecResevationEnt.Validate("Location Code", AssemblyLines."Location Code");
                            lrecResevationEnt.Validate("Source Type", 901);
                            lrecResevationEnt.Validate("Source Subtype", 1);
                            lrecResevationEnt.Validate("Lot No.", lrecTransLineLot."BWK Lot No.");
                            lrecResevationEnt.Validate("Quantity (Base)", -lrecTransLineLot."BWK Quantity");
                            lrecResevationEnt.Validate("Expiration Date", lrecTransLineLot."BWK Expire Date");
                            lrecResevationEnt.Insert();

                        until lrecTransLineLot.Next = 0; // วนข้อมูล Table Lot หากมีมากกว่า 1 LOT
                    end;
            end;

        end;
    end;

}