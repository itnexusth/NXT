report 63015 "NXT Print Sticker Item Ledger"
{
    DefaultLayout = RDLC;
    ApplicationArea = Manufacturing;
    Caption = 'NXT Print Sticker';
    RDLCLayout = '.\.vscode\63-Inventory\ReportDesigner\Report_63015_PrintStickerImageItemLed.rdl';
    UsageCategory = ReportsAndAnalysis;

    dataset
    {

        dataitem("Item Ledger Entry"; "Item Ledger Entry")
        {
            DataItemTableView = sorting("Order Type", "Order No.", "Order Line No.", "Entry Type", "Prod. Order Comp. Line No.");
            column(Posting_Date; Format(gPostingDate, 0, '<Day,2>/<Month,2>/<Year4>')) { }
            column(Document_No_; "Document No.") { }
            column(Item_No_; "Item No.") { }
            column(Quantity; gQuantity) { }
            column(gItemDes; gItemDes) { }
            column(BWK_Unit; "Unit of Measure Code") { }

            dataitem(TmpReservationEntry; "Reservation Entry")
            {
                UseTemporary = true;

                column(LotNo; "Lot No.") { }
                column(Serial_No_; "Serial No.") { }
                column(LotQuantity; Abs("Quantity")) { }
                column(gFirstLine; gFirstLine) { }
                column(QRCode; QRCode) { }
                column(gQrText; gQrText) { }
                column(OrderNo; OrderNo) { }
                column(BWK_Expire_Date; "Expiration Date") { }
                column(Lables_1; Lables[1]) { }
                column(Lables_2; Lables[2]) { }
                column(Lables_3; Lables[3]) { }
                column(Lables_4; Lables[4]) { }
                column(Lables_5; Lables[5]) { }
                column(Lables_6; Lables[6]) { }
                column(Lables_7; Lables[7]) { }
                column(Lables_8; Lables[8]) { }
                column(ResultLables; ResultLables) { }
                column(QTYLables; QTYLables) { }

                trigger OnAfterGetRecord()
                var
                    i: Integer;
                begin
                    ResultLables := '';
                    Clear(QTYLables);

                    gFirstLine += 1;
                    HHQRCodeLabelSetup.Reset();
                    HHQRCodeLabelSetup.SetFilter("BWK Document Type", '%1', HHQRCodeLabelSetup."BWK Document Type"::"Item Ledger Entry");
                    if HHQRCodeLabelSetup.FindFirst() then begin
                        //genarate QR Code
                        // gQrText := 'Doc No.:' + gOrderNo + Crlf + 'Item No.:' + gItemNo;
                        // if "BWK Lot No." <> '' then
                        //     gQrText += Crlf + 'Lot :' + "BWK Lot No.";
                        // if "BWK Serial No." <> '' then
                        //     gQrText += Crlf + 'SN :' + "BWK Serial No.";
                        // if "BWK Expire Date" <> 0D then
                        //     gQrText += Crlf + 'EXP :' + Format("BWK Expire Date");
                        // gQrText := 'Doc :' + gOrderNo + Format(HandHeldSetup."BWK Separator QR of Label") + 'Item :' + gItemNo;
                        if HHQRCodeLabelSetup."BWK Show Item In QR Code" then
                            gQrText := 'Item :' + gItemNo;
                        if (TmpReservationEntry."Lot No." <> '') and (HHQRCodeLabelSetup."BWK Show Lot In QR Code") then
                            gQrText += Format(HandHeldSetup."BWK Separator QR of Label") + 'Lot :' + TmpReservationEntry."Lot No.";
                        if (TmpReservationEntry."Serial No." <> '') and (HHQRCodeLabelSetup."BWK Show Serial In QR Code") then
                            gQrText += Format(HandHeldSetup."BWK Separator QR of Label") + 'SN :' + TmpReservationEntry."Serial No.";
                        if (TmpReservationEntry."Expiration Date" <> 0D) and (HHQRCodeLabelSetup."BWK Show EXP In QR Code") then
                            gQrText += Format(HandHeldSetup."BWK Separator QR of Label") + 'EXP :' + Format(TmpReservationEntry."Expiration Date", 0, '<Day,2>/<Month,2>/<Year4>');
                        OrderNo := gOrderNo;
                        QRCode := FunctionQRCode.CreateBarcodeNew(gQrText);
                        //End genarate QR Code
                    end else
                        HHQRCodeLabelSetup.TestField("BWK Document Type", HHQRCodeLabelSetup."BWK Document Type"::"Item Ledger Entry");

                    for i := 1 to 8 do begin
                        HHSequenceLabelSetup.Reset();
                        if i = 1 then
                            HHSequenceLabelSetup.SetFilter("BWK Show Sequence", '%1', HHSequenceLabelSetup."BWK Show Sequence"::"1");
                        if i = 2 then
                            HHSequenceLabelSetup.SetFilter("BWK Show Sequence", '%1', HHSequenceLabelSetup."BWK Show Sequence"::"2");
                        if i = 3 then
                            HHSequenceLabelSetup.SetFilter("BWK Show Sequence", '%1', HHSequenceLabelSetup."BWK Show Sequence"::"3");
                        if i = 4 then
                            HHSequenceLabelSetup.SetFilter("BWK Show Sequence", '%1', HHSequenceLabelSetup."BWK Show Sequence"::"4");
                        if i = 5 then
                            HHSequenceLabelSetup.SetFilter("BWK Show Sequence", '%1', HHSequenceLabelSetup."BWK Show Sequence"::"5");
                        if i = 6 then
                            HHSequenceLabelSetup.SetFilter("BWK Show Sequence", '%1', HHSequenceLabelSetup."BWK Show Sequence"::"6");
                        if i = 7 then
                            HHSequenceLabelSetup.SetFilter("BWK Show Sequence", '%1', HHSequenceLabelSetup."BWK Show Sequence"::"7");
                        if i = 8 then
                            HHSequenceLabelSetup.SetFilter("BWK Show Sequence", '%1', HHSequenceLabelSetup."BWK Show Sequence"::"8");
                        if HHSequenceLabelSetup.FindFirst() then begin
                            if HHSequenceLabelSetup."BWK Field" = HHSequenceLabelSetup."BWK Field"::"Document No." then
                                Lables[i] := 'DOC NO. : ' + gOrderNo;
                            if HHSequenceLabelSetup."BWK Field" = HHSequenceLabelSetup."BWK Field"::"Posting Date" then
                                Lables[i] := 'POSTING DATE : ' + Format(gPostingDate, 0, '<Day,2>/<Month,2>/<Year4>');
                            if HHSequenceLabelSetup."BWK Field" = HHSequenceLabelSetup."BWK Field"::"Item Description" then
                                Lables[i] := 'ITEM DESC. : ' + gItemDes;
                            if HHSequenceLabelSetup."BWK Field" = HHSequenceLabelSetup."BWK Field"::"Item No." then
                                Lables[i] := 'ITEM : ' + gItemNo;
                            if HHSequenceLabelSetup."BWK Field" = HHSequenceLabelSetup."BWK Field"::"Lot No." then
                                Lables[i] := 'LOT : ' + TmpReservationEntry."Lot No.";
                            if HHSequenceLabelSetup."BWK Field" = HHSequenceLabelSetup."BWK Field"::"Expiration Date" then
                                Lables[i] := 'EXP Date : ' + Format(TmpReservationEntry."Expiration Date", 0, '<Day,2>/<Month,2>/<Year4>');
                            if HHSequenceLabelSetup."BWK Field" = HHSequenceLabelSetup."BWK Field"::Quantity then
                                Lables[i] := 'Quantity : ' + Format(Abs(TmpReservationEntry.Quantity)) + ' ' + Format("Item Ledger Entry"."NXT Base Unit of Measure");
                            if HHSequenceLabelSetup."BWK Field" = HHSequenceLabelSetup."BWK Field"::"Serial No." then
                                Lables[i] := 'SN : ' + TmpReservationEntry."Serial No.";
                        end;
                    end;
                    for i := 1 to 8 do begin
                        if Lables[i] <> '' then
                            if ResultLables = '' then
                                ResultLables := Lables[i]
                            else begin
                                if i = 5 then
                                    QTYLables := Lables[i]
                                else
                                    ResultLables += Crlf + Lables[i];
                            end;
                    end;
                end;
                // }
            }


            trigger OnAfterGetRecord()
            var
                lrecReservEntry: Record "Reservation Entry";

                EntryNum: Integer;
                ReservationEntry: Record "Reservation Entry";
                SalesHeader: Record "Sales Header";
                SalesLine: Record "Sales Line";
                PurchaseHeader: Record "Purchase Header";
                PurchaseLine: Record "Purchase Line";
                TransferHeader: Record "Transfer Header";
                TransferLine: Record "Transfer Line";
                LItem: Record Item;
                PhysJournalLine: Record "Item Journal Line";
                PositiveJournalLine: Record "Item Journal Line";
                NegativeJournalLine: Record "Item Journal Line";
                ReclassJournalLine: Record "Item Journal Line";
                AssemblyHeader: Record "Assembly Header";
                AssemblyLine: Record "Assembly Line";
                ReservationLineLot: Record "Reservation Entry";
                HHTransactionLineLotFind: Record "BWK HH Transaction Line Lot";
                ItemTrackingCode: Record "Item Tracking Code";
            begin
                TmpReservationEntry.Reset();
                TmpReservationEntry.DeleteAll();

                LItem.Reset();
                LItem.Get("Item Ledger Entry"."Item No.");
                gItemNo := "Item Ledger Entry"."Item No.";
                gItemDes := LItem.Description + LItem."Description 2";
                gQuantity := "Item Ledger Entry".Quantity;

                gOrderNo := "Item Ledger Entry"."Order No.";
                if gOrderNo = '' then
                    gOrderNo := "Item Ledger Entry"."Document No.";

                gPostingDate := "Item Ledger Entry"."Posting Date";

                case QtyQR of
                    QtyQR::"Output Qty 1 to 1 QR":
                        begin
                            for gCountNum := 1 to Round("Item Ledger Entry".Quantity, 1, '=') do begin
                                TmpReservationEntry.Init();
                                if "Item Ledger Entry"."Order No." <> '' then begin
                                    TmpReservationEntry."Source ID" := "Item Ledger Entry"."Order No.";
                                    TmpReservationEntry."Source Ref. No." := "Item Ledger Entry"."Order Line No.";
                                end else begin
                                    TmpReservationEntry."Source ID" := "Item Ledger Entry"."Document No.";
                                    TmpReservationEntry."Source Ref. No." := "Item Ledger Entry"."Document Line No.";
                                end;
                                gSequence += 1;
                                TmpReservationEntry."Entry No." := gSequence;
                                TmpReservationEntry."Item No." := "Item Ledger Entry"."Item No.";
                                TmpReservationEntry."Location Code" := "Item Ledger Entry"."Location Code";
                                TmpReservationEntry.Quantity := 1;
                                TmpReservationEntry."Lot No." := "Item Ledger Entry"."Lot No.";
                                TmpReservationEntry."Serial No." := "Item Ledger Entry"."Serial No.";
                                TmpReservationEntry."Expiration Date" := "Item Ledger Entry"."Expiration Date";
                                TmpReservationEntry.Insert;
                            end;
                            gFirstLine := 0;
                        end;

                    QtyQR::"Output Qty Line to 1 QR":
                        begin
                            TmpReservationEntry.Init();
                            if "Item Ledger Entry"."Order No." <> '' then begin
                                TmpReservationEntry."Source ID" := "Item Ledger Entry"."Order No.";
                                TmpReservationEntry."Source Ref. No." := "Item Ledger Entry"."Order Line No.";
                            end else begin
                                TmpReservationEntry."Source ID" := "Item Ledger Entry"."Document No.";
                                TmpReservationEntry."Source Ref. No." := "Item Ledger Entry"."Document Line No.";
                            end;
                            gSequence += 1;
                            TmpReservationEntry."Entry No." := gSequence;
                            TmpReservationEntry."Item No." := "Item Ledger Entry"."Item No.";
                            TmpReservationEntry."Location Code" := "Item Ledger Entry"."Location Code";
                            TmpReservationEntry."Lot No." := "Item Ledger Entry"."Lot No.";
                            TmpReservationEntry."Serial No." := "Item Ledger Entry"."Serial No.";
                            TmpReservationEntry."Expiration Date" := "Item Ledger Entry"."Expiration Date";
                            TmpReservationEntry.Quantity := "Item Ledger Entry".Quantity;
                            TmpReservationEntry.Insert;
                        end;
                end;
            end;

        }
    }

    requestpage
    {
        layout
        {
            area(content)
            {
                group(Options)
                {
                    Caption = 'Options';
                    field(QtyQR; QtyQR)
                    {
                        Caption = 'Quantity QR of Sticker';
                        ApplicationArea = all;
                    }
                }
            }
        }
        trigger OnOpenPage()
        var
            myInt: Integer;
        begin
            SalesSetup.Reset();
            SalesSetup.Get();

            QtyQR := SalesSetup."BWK Quantity QR of Sticker";
        end;
    }

    trigger OnInitReport()
    begin
        Crlf[1] := 13; //ถอด text askii
        Crlf[2] := 10;
    end;

    trigger OnPreReport()
    begin
        gSequence := 0;

    end;

    var
        // temp: Record TempBlob;
        temp: Codeunit "Temp Blob";
        gDescription: Text;
        gExtDocNum: Text;
        lrecProdOrderLine: Record "Prod. Order Line";
        Crlf: Text[2];
        gComment: Text;
        gQuantity: Decimal;
        gFirstLine: Integer;
        gDim2: Text;
        gEmployeeCode: Text;
        gQrText: Text;
        gSumQuantity: Decimal;
        lrecCountEntry, gCountNum : Integer;
        gItem: Record Item;
        gSumQuantityLot: Decimal;
        gCustomerNo: Text;
        CHHCustomer2: Text[100];
        gCustomerName: Text;
        Project: Text[1000];
        DimensionValue: Record "Dimension Value";
        gItemDes: Text;
        gPPDNo: Text;
        gItemNo: Text;
        gSONo: Text;
        FunctionQRCode: Codeunit "BWK Function Hanheld";
        QRCode: Text;//By Lek Add QR Code
        gOrderNo: Code[20];
        OrderNo: Text[100];
        gPostingDate: Date;
        gSequence: Integer;
        HandHeldSetup: Record "BWK Handheld Setup";
        HHQRCodeLabelSetup: Record "BWK HH QR Code of Label Setup";
        HHSequenceLabelSetup: Record "BWK HH Sequence of Label Setup";
        ShowSerial, ShowLot, ShowItem, ShowExp : Boolean;
        Lables: array[8] of Text;
        QtyQR: Option "Output Qty 1 to 1 QR","Output Qty Line to 1 QR";
        SalesSetup: Record "BWK Handheld Setup";
        ResultLables: Text;
        QTYLables: Text;
}