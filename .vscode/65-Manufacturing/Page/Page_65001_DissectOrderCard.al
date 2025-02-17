page 65001 "NXT - HH Dissect Order Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "BWK HH Transaction Header";
    InsertAllowed = false;
    ModifyAllowed = true;
    DeleteAllowed = false;
    RefreshOnActivate = true;
    Caption = 'Hanheld - Dissect Order Card (Bigwork)';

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
                        InsertNegative(Rec."BWK Order No.");
                        InsertPositive(Rec."BWK Order No.");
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
            part("NXT HH Dissect Order Subform"; "NXT HH Dissect Order Subform")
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
                    CheckQuantity();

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

    procedure InsertTransactionLinesTemp(WHEntry: Record "Warehouse Entry")
    var
        WarehouseEntFilter: Record "Warehouse Entry";
        EntryNo: Integer;
        TotalQuantity: Decimal;
    begin
        // ค้นหา Entry No. ล่าสุดเพื่อใช้เป็นค่าถัดไป
        // TransEnt.DeleteAll();
        TransEntry.Reset();
        if TransEntry.FindLast() then
            EntryNo := TransEntry."Entry No." + 1
        else
            EntryNo := 1; // ถ้ายังไม่มีข้อมูลให้ใช้ค่าเริ่มต้นเป็น 1

        // กรองข้อมูลตามเงื่อนไขที่ต้องการ Group
        WarehouseEntFilter.Reset();
        WarehouseEntFilter.SetFilter("Item No.", '%1', WHEntry."Item No.");
        WarehouseEntFilter.SetFilter("Lot No.", '%1', WHEntry."Lot No.");
        WarehouseEntFilter.SetFilter("Location Code", '%1', WHEntry."Location Code");
        WarehouseEntFilter.SetFilter("Bin Code", '%1', WHEntry."Bin Code");

        // รวมค่า Quantity ทั้งหมดตามกลุ่ม
        if WarehouseEntFilter.FindFirst() then begin
            WarehouseEntFilter.CalcSums(Quantity);
            TotalQuantity := WarehouseEntFilter.Quantity;

            if TotalQuantity <> 0 then begin
                // ตรวจสอบว่ามีข้อมูลเดิมอยู่ใน TransEntry หรือไม่
                TransEntry.Reset();
                TransEntry.SetRange("Item No.", WHEntry."Item No.");
                TransEntry.SetRange("Lot No.", WHEntry."Lot No.");
                TransEntry.SetRange("Location Code", WHEntry."Location Code");
                TransEntry.SetRange("Bin Code", WHEntry."Bin Code");

                if TransEntry.FindFirst() then begin
                    // ถ้ามีบรรทัดเดิมอยู่แล้ว ให้ Update ค่า Quantity
                    TransEntry.Validate(Quantity, TransEntry.Quantity + TotalQuantity);
                    TransEntry.Modify();
                end else begin
                    // ถ้ายังไม่มีข้อมูล ให้ Insert บรรทัดใหม่
                    TransEntry.Init();
                    TransEntry.Validate("Entry No.", EntryNo);
                    TransEntry.Validate("Document No.", WHEntry."Source No.");
                    TransEntry.Validate("Item No.", WHEntry."Item No.");
                    TransEntry.Validate("Location Code", WHEntry."Location Code");
                    TransEntry.Validate("Lot No.", WHEntry."Lot No.");
                    TransEntry.Validate("Bin Code", WHEntry."Bin Code");
                    TransEntry.Validate(Quantity, TotalQuantity);
                    TransEntry.Validate("Expiration Date", WHEntry."Expiration Date");
                    TransEntry.Insert();
                end;
            end;
        end
        else
            Error(StrSubstNo('There is no data or inventory in this Location. Please check the Location code: %1', WHEntry."Location Code"));
    end;

    procedure InsertTransactionLinesTemp(ItemLedgEnt: Record "Item Ledger Entry")
    var
        ItemLedgFilter: Record "Item Ledger Entry";
        EntryNo: Integer;
        TotalQuantity: Decimal;
    begin
        // ค้นหา Entry No. ล่าสุดเพื่อใช้เป็นค่าถัดไป
        TransEntry.Reset();
        if TransEntry.FindLast() then
            EntryNo := TransEntry."Entry No." + 1
        else
            EntryNo := 1; // ถ้ายังไม่มีข้อมูลให้ใช้ค่าเริ่มต้นเป็น 1

        // กรองข้อมูลตามเงื่อนไขที่ต้องการ Group
        ItemLedgFilter.Reset();
        ItemLedgFilter.SetFilter("Document No.", '%1', ItemLedgEnt."Document No.");
        ItemLedgFilter.SetFilter("Lot No.", '%1', ItemLedgEnt."Lot No.");
        ItemLedgFilter.SetFilter("Location Code", '%1', ItemLedgEnt."Location Code");
        ItemLedgFilter.SetFilter("BWK Bin Code", '%1', ItemLedgEnt."BWK Bin Code");

        // รวมค่า Quantity ทั้งหมดตามกลุ่ม
        if ItemLedgFilter.FindFirst() then begin
            ItemLedgFilter.CalcSums("Remaining Quantity");
            TotalQuantity := ItemLedgFilter."Remaining Quantity";

            if TotalQuantity <> 0 then begin
                // ตรวจสอบว่ามีข้อมูลเดิมอยู่ใน TransEntry หรือไม่
                TransEntry.Reset();
                TransEntry.SetRange("Item No.", ItemLedgFilter."Item No.");
                TransEntry.SetRange("Lot No.", ItemLedgFilter."Lot No.");
                TransEntry.SetRange("Location Code", ItemLedgFilter."Location Code");
                TransEntry.SetRange("Bin Code", ItemLedgFilter."BWK Bin Code");

                if TransEntry.FindFirst() then begin
                    // ถ้ามีบรรทัดเดิมอยู่แล้ว ให้ Update ค่า Quantity
                    TransEntry.Quantity += TotalQuantity;
                    TransEntry.Modify(true);
                end else begin
                    // ถ้ายังไม่มีข้อมูล ให้ Insert บรรทัดใหม่
                    TransEntry.Init();
                    TransEntry.Validate("Entry No.", EntryNo);
                    TransEntry.Validate("Document No.", ItemLedgFilter."Document No.");
                    TransEntry.Validate("Item No.", ItemLedgFilter."Item No.");
                    TransEntry.Validate("Location Code", ItemLedgFilter."Location Code");
                    TransEntry.Validate("Lot No.", ItemLedgFilter."Lot No.");
                    TransEntry.Validate("Bin Code", ItemLedgFilter."BWK Bin Code");
                    TransEntry.Validate(Quantity, TotalQuantity);
                    TransEntry.Validate("Expiration Date", ItemLedgFilter."Expiration Date");
                    TransEntry.Insert(true);
                end;
            end;
        end;
        // end else
        //     Error(StrSubstNo('No inventory data found in Location: %1 for Item: %2, Lot: %3', ItemLedgEnt."Location Code", ItemLedgEnt."Item No.", ItemLedgEnt."Lot No."));
    end;

    procedure InsertNegative(DocNo: Code[20])
    var
        DissectHeader: Record "NXT Dissect Order Header";
        DissectLines: Record "Item Journal Line";
        TransLines: Record "BWK HH Transaction Line";
        LinesNo: Integer;
        TransactionLineLot: Record "BWK HH Transaction Line Lot";
        Items: Record Item;
    begin
        DissectLines.Reset();
        DissectLines.SetFilter("Document No.", '%1', DocNo);
        DissectLines.SetFilter("Entry Type", '%1', DissectLines."Entry Type"::"Negative Adjmt.");
        if DissectLines.FindFirst() then begin
            repeat
                TransLines.Reset();
                if TransLines.FindLast() then begin
                    TransLines.Init();
                    TransLines.Validate("BWK Document Type", Rec."BWK Document Type");
                    TransLines.Validate("BWK Document No.", Rec."BWK No.");
                    TransLines.Validate("BWK Line No.", TransLines."BWK Line No." + 10000);
                    TransLines.Validate("BWK Journal Type", DissectLines."Entry Type");
                    TransLines.Validate("BWK Item No.", DissectLines."Item No.");
                    TransLines.Validate("BWK Unit", DissectLines."Unit of Measure Code");
                    TransLines.Validate("BWK Location Code", DissectLines."Location Code");
                    TransLines.Validate("BWK Bin Code", DissectLines."Bin Code");
                    TransLines.Validate("BWK Unit Cost", DissectLines."Unit Cost");

                    if not Items.Get(DissectLines."Item No.") then
                        Items.Init();

                    TransLines.Validate("BWK Item Tracking Code", Items."Item Tracking Code");

                    TransLines.Insert();
                end;
            until DissectLines.Next = 0;
        end;
    end;

    procedure InsertPositive(DocNo: Code[20])
    var
        DissectHeader: Record "NXT Dissect Order Header";
        DissectLines: Record "Item Journal Line";
        TransLines: Record "BWK HH Transaction Line";
        LinesNo: Integer;
        TransactionLineLot: Record "BWK HH Transaction Line Lot";
        Items: Record Item;
    begin
        DissectLines.Reset();
        DissectLines.SetFilter("Document No.", '%1', DocNo);
        DissectLines.SetFilter("Entry Type", '%1', DissectLines."Entry Type"::"Positive Adjmt.");
        if DissectLines.FindFirst() then begin
            repeat
                TransLines.Reset();
                if TransLines.FindLast() then begin
                    TransLines.Init();
                    TransLines.Validate("BWK Document Type", Rec."BWK Document Type");
                    TransLines.Validate("BWK Document No.", Rec."BWK No.");
                    TransLines.Validate("BWK Line No.", TransLines."BWK Line No." + 10000);
                    TransLines.Validate("BWK Journal Type", DissectLines."Entry Type");
                    TransLines.Validate("BWK Item No.", DissectLines."Item No.");
                    TransLines.Validate("BWK Unit", DissectLines."Unit of Measure Code");
                    TransLines.Validate("BWK Location Code", DissectLines."Location Code");
                    TransLines.Validate("BWK Bin Code", DissectLines."Bin Code");
                    TransLines.Validate("BWK Unit Cost", DissectLines."Unit Cost");

                    if not Items.Get(DissectLines."Item No.") then
                        Items.Init();

                    TransLines.Validate("BWK Item Tracking Code", Items."Item Tracking Code");

                    TransLines.Insert();
                end;
            until DissectLines.Next = 0;
        end;
    end;


    procedure InsertLotForJnl(TransLines: Record "BWK HH Transaction Line"; ItemJnlLines: Record "Item Journal Line")
    var
        TransLotLines: Record "BWK HH Transaction Line Lot";
        EntryNo: Integer;
        Lotinfo: Record "Lot No. Information";
        ResevationEnt: Record "Reservation Entry";
        ItemLedg: Record "Item Ledger Entry";
        Location: Record Location;
        WHEntry: Record "Warehouse Entry";
    begin
        // หาข้อมูล Lot ใน Line ที่่ได้มีการใส่ข้อมูลไว้
        ResevationEnt.Reset();
        if ResevationEnt.FindLast() then
            EntryNo := ResevationEnt."Entry No.";

        TransLotLines.Reset();
        TransLotLines.SetFilter("BWK Document Type", '%1', TransLines."BWK Document Type");
        TransLotLines.SetFilter("BWK Document No.", '%1', TransLines."BWK Document No.");
        TransLotLines.SetFilter("BWK Line No.", '%1', TransLines."BWK Line No.");
        if TransLotLines.FindFirst() then begin
            Case ItemJnlLines."Entry Type" of
                ItemJnlLines."Entry Type"::"Negative Adjmt.":
                    begin
                        Location.Reset();
                        Location.SetFilter(Code, '%1', TransLines."BWK Location Code");
                        if Location.FindFirst() then begin
                            case Location."Bin Mandatory" of
                                true:
                                    begin
                                        WHEntry.Reset();
                                        WHEntry.SetFilter("Item No.", '%1', TransLines."BWK Item No.");
                                        WHEntry.SetFilter("Location Code", '%1', TransLines."BWK Location Code");
                                        WHEntry.SetFilter("Lot No.", '%1', TransLotLines."BWK Lot No.");
                                        WHEntry.SetFilter("Bin Code", '%1', TransLines."BWK Bin Code");
                                        if WHEntry.FindFirst() then begin
                                            WHEntry.CalcSums(Quantity);
                                            if WHEntry.Quantity < ItemJnlLines.Quantity then
                                                Error(StrSubstNo('จำนวน Qunantity ของ LOT : %1 น้อยกว่า จำนวน Negative Quantity', TransLotLines."BWK Lot No."));

                                            ResevationEnt.init();
                                            ResevationEnt.Validate("Source ID", HHSetup."BWK HH Item Jnl.Template Name");
                                            ResevationEnt.Validate("Source Batch Name", HHSetup."BWK HH Item Journal Batch Name");
                                            ResevationEnt.Validate("Source Type", 83);
                                            ResevationEnt.Validate("Source Subtype", 3);
                                            ResevationEnt.Validate("Entry No.", EntryNo + 1);
                                            ResevationEnt.Validate("Item No.", TransLotLines."BWK Item No.");
                                            ResevationEnt.Validate("Lot No.", TransLotLines."BWK Lot No.");
                                            ResevationEnt.Validate("Location Code", ItemJnlLines."Location Code");
                                            ResevationEnt.Validate("Expiration Date", TransLines."BWK Exp Date");
                                            ResevationEnt.Validate("Quantity (Base)", -TransLines."BWK Quantity");
                                            ResevationEnt.Validate(Positive, false);
                                            ResevationEnt.Validate("Source Ref. No.", ItemJnlLines."Line No.");
                                            ResevationEnt.Validate("Reservation Status", ResevationEnt."Reservation Status"::Surplus);
                                            ResevationEnt.Validate("Creation Date", Today);
                                            ResevationEnt.Insert(true);

                                        end;
                                    end;
                                false:
                                    begin
                                        ItemLedg.Reset();
                                        ItemLedg.SetFilter("Item No.", '%1', ItemJnlLines."Item No.");
                                        ItemLedg.SetFilter("Lot No.", '%1', TransLotLines."BWK Lot No.");
                                        ItemLedg.SetFilter("Location Code", '%1', TransLines."BWK Location Code");
                                        if ItemLedg.FindFirst() then begin
                                            ItemLedg.CalcSums("Remaining Quantity");
                                            if ItemLedg."Remaining Quantity" < ItemJnlLines.Quantity then
                                                Error('จำนวน Qunantity ใน LOT น้อยกว่า จำนวน Negative Quantity');

                                            ResevationEnt.init();
                                            ResevationEnt.Validate("Source ID", HHSetup."BWK HH Item Jnl.Template Name");
                                            ResevationEnt.Validate("Source Batch Name", HHSetup."BWK HH Item Journal Batch Name");
                                            ResevationEnt.Validate("Source Type", 83);
                                            ResevationEnt.Validate("Source Subtype", 3);
                                            ResevationEnt.Validate("Entry No.", EntryNo + 1);
                                            ResevationEnt.Validate("Item No.", TransLotLines."BWK Item No.");
                                            ResevationEnt.Validate("Lot No.", TransLotLines."BWK Lot No.");
                                            ResevationEnt.Validate("Location Code", ItemJnlLines."Location Code");
                                            ResevationEnt.Validate("Expiration Date", TransLines."BWK Exp Date");
                                            ResevationEnt.Validate(Positive, false);
                                            ResevationEnt.Validate("Quantity (Base)", -TransLines."BWK Quantity");
                                            ResevationEnt.Validate("Source Ref. No.", ItemJnlLines."Line No.");
                                            ResevationEnt.Validate("Reservation Status", ResevationEnt."Reservation Status"::Surplus);
                                            ResevationEnt.Validate("Creation Date", Today);

                                            ResevationEnt.Insert(true);
                                        end;
                                    end;

                            end;
                        end;

                    end;
                ItemJnlLines."Entry Type"::"Positive Adjmt.":
                    begin
                        repeat
                            ResevationEnt.init();
                            ResevationEnt.Validate("Source ID", HHSetup."BWK HH Item Jnl.Template Name");
                            ResevationEnt.Validate("Source Batch Name", HHSetup."BWK HH Item Journal Batch Name");
                            ResevationEnt.Validate("Source Type", 83);
                            ResevationEnt.Validate("Source Subtype", 2);
                            ResevationEnt.Validate("Entry No.", EntryNo + 1);
                            ResevationEnt.Validate("Item No.", TransLotLines."BWK Item No.");
                            ResevationEnt.Validate("Lot No.", TransLotLines."BWK Lot No.");
                            ResevationEnt.Validate("Location Code", ItemJnlLines."Location Code");
                            ResevationEnt.Validate("Quantity (Base)", TransLotLines."BWK Quantity");
                            ResevationEnt.Validate("Expiration Date", TransLotLines."BWK Expire Date");
                            ResevationEnt.Validate("Source Ref. No.", ItemJnlLines."Line No.");
                            ResevationEnt.Validate("Reservation Status", ResevationEnt."Reservation Status"::Surplus);
                            ResevationEnt.Validate("Creation Date", Today);
                            ResevationEnt.Insert(true);
                            EntryNo += 1;
                        until TransLotLines.Next = 0;
                    end;
            End;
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
                repeat
                    UpdateDissectOrderLines(TransLines);

                    PostedTransLines.Init();
                    PostedTransLines.TransferFields(TransLines);
                    PostedTransLines.Insert(true);

                    PostedTransLines.Validate("BWK Exp Date", TransLines."BWK Exp Date");
                    PostedTransLines.Modify(true);
                until TransLines.Next = 0;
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
            Rec."BWK Document Type"::"Dissect Order":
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

                                    end;
                                lrecTransactionLine."BWK Journal Type"::"Positive Adjmt.":
                                    begin
                                        // if not TransactionHeader.Get(Rec."BWK Document Type", Rec."BWK Document No.") then
                                        //     TransactionHeader.Init();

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

    procedure UpdateDissectOrderLines(lrecTransLines: Record "BWK HH Transaction Line")
    var
        lrecDissectOrderLines: Record "Item Journal Line";
        lrecResevationEnt: Record "Reservation Entry";
        lrecTransLineLot: Record "BWK HH Transaction Line Lot";
        EntryNo: Integer;
        Quantity: Decimal;
    begin
        lrecDissectOrderLines.Reset();
        lrecDissectOrderLines.SetRange("Document No.", Rec."BWK Order No.");
        lrecDissectOrderLines.SetRange("Item No.", lrecTransLines."BWK Item No.");
        if lrecDissectOrderLines.FindFirst() then begin
            lrecTransLineLot.Reset();
            lrecTransLineLot.SetRange("BWK Document Type", lrecTransLines."BWK Document Type");
            lrecTransLineLot.SetRange("BWK Document No.", lrecTransLines."BWK Document No.");
            lrecTransLineLot.SetRange("BWK Line No.", lrecTransLines."BWK Line No.");
            lrecTransLineLot.SetRange("BWK Item No.", lrecTransLines."BWK Item No.");
            if lrecTransLineLot.FindSet() then begin
                EntryNo := 1;

                // ลบ LOT ที่มีทั้งหมดออกก่อน
                lrecResevationEnt.Reset();
                lrecResevationEnt.SetRange("Item No.", lrecDissectOrderLines."Item No.");
                lrecResevationEnt.SetRange("Source Ref. No.", lrecDissectOrderLines."Line No.");
                if lrecResevationEnt.FindSet() then begin
                    repeat
                        lrecResevationEnt.Delete(true);
                    until lrecResevationEnt.Next = 0;
                end;
                // ------------------------

                lrecDissectOrderLines.Validate(Quantity, lrecTransLines."BWK Quantity");
                lrecDissectOrderLines.Modify(true);

                case lrecTransLines."BWK Journal Type" of
                    lrecTransLines."BWK Journal Type"::"Negative Adjmt.":
                        begin
                            repeat
                                lrecResevationEnt.Reset();
                                if lrecResevationEnt.FindLast() then
                                    EntryNo := lrecResevationEnt."Entry No.";

                                lrecResevationEnt.Init();
                                lrecResevationEnt.Validate("Entry No.", EntryNo + 1);
                                lrecResevationEnt.Validate("Source ID", lrecDissectOrderLines."Journal Template Name");
                                lrecResevationEnt.Validate("Source Batch Name", lrecDissectOrderLines."Journal Batch Name");
                                lrecResevationEnt.Validate("Reservation Status", lrecResevationEnt."Reservation Status"::Prospect);
                                lrecResevationEnt.Validate("Source Ref. No.", lrecDissectOrderLines."Line No.");
                                lrecResevationEnt.Validate("Item No.", lrecDissectOrderLines."Item No.");
                                lrecResevationEnt.Validate("Location Code", lrecDissectOrderLines."Location Code");
                                lrecResevationEnt.Validate("Source Type", 83);
                                lrecResevationEnt.Validate("Source Subtype", 3);
                                lrecResevationEnt.Validate("Lot No.", lrecTransLineLot."BWK Lot No.");
                                lrecResevationEnt.Validate("Quantity (Base)", -lrecTransLineLot."BWK Quantity");
                                lrecResevationEnt.Validate("Expiration Date", lrecTransLineLot."BWK Expire Date");
                                lrecResevationEnt.Insert();

                            until lrecTransLineLot.Next = 0;
                        end;
                    lrecTransLines."BWK Journal Type"::"Positive Adjmt.":
                        begin
                            repeat
                                lrecResevationEnt.Reset();
                                if lrecResevationEnt.FindLast() then
                                    EntryNo := lrecResevationEnt."Entry No.";

                                lrecResevationEnt.Init();
                                lrecResevationEnt.Validate("Entry No.", EntryNo + 1);
                                lrecResevationEnt.Validate("Source ID", lrecDissectOrderLines."Journal Template Name");
                                lrecResevationEnt.Validate("Source Batch Name", lrecDissectOrderLines."Journal Batch Name");
                                lrecResevationEnt.Validate("Reservation Status", lrecResevationEnt."Reservation Status"::Prospect);
                                lrecResevationEnt.Validate("Source Ref. No.", lrecDissectOrderLines."Line No.");
                                lrecResevationEnt.Validate("Item No.", lrecDissectOrderLines."Item No.");
                                lrecResevationEnt.Validate("Location Code", lrecDissectOrderLines."Location Code");
                                lrecResevationEnt.Validate("Source Type", 83);
                                lrecResevationEnt.Validate("Source Subtype", 2);
                                lrecResevationEnt.Validate("Lot No.", lrecTransLineLot."BWK Lot No.");
                                lrecResevationEnt.Validate("Quantity (Base)", lrecTransLineLot."BWK Quantity");
                                lrecResevationEnt.Validate("Expiration Date", lrecTransLineLot."BWK Expire Date");
                                lrecResevationEnt.Insert();

                            until lrecTransLineLot.Next = 0;
                        end;
                end;

            end;
        end;

    end;

}