page 63103 "NXT Dissect Order Card"
{
    PageType = Document;
    Caption = 'Dissect Order';
    ApplicationArea = All;
    // UsageCategory = Administration;
    SourceTable = "NXT Dissect Order Header";
    DataCaptionExpression = Rec."No." + ' ' + Rec."Item No." + ' ' + Rec.Description + Rec."Description 2";

    layout
    {
        area(Content)
        {
            group(General)
            {
                Editable = Rec.Status = Rec.Status::Open;
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    begin
                        if Rec."AssistEdit"(Xrec) then
                            CurrPage.Update();
                    end;


                }
                field("Sale Order No."; Rec."Sale Order No.")
                {
                    ApplicationArea = All;
                }
                field("Sell-To Customer No."; Rec."Sell-To Customer No.")
                {
                    ApplicationArea = All;
                }
                field("Sell-To Customer Name"; Rec."Sell-To Customer Name")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }
                field("Due Date"; Rec."Due Date")
                {
                    ApplicationArea = All;
                }
                field("Starting Date"; Rec."Starting Date")
                {
                    ApplicationArea = All;
                }
                field("Ending Date"; Rec."Ending Date")
                {
                    ApplicationArea = All;
                }

                field(Comment; Rec.Comment)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                }

                field("Item No."; Rec."Item No.")
                {
                    ApplicationArea = All;
                    // Editable = (Rec."Sale Order No." = '');
                    Importance = Promoted;

                    trigger OnLookup(var Text: Text): Boolean
                    var
                        lRecItem: Record Item;
                        lRecSalesLine: Record "Sales Line";
                    begin


                        If Rec."Sale Order No." = '' then begin
                            lRecItem.Reset();
                            lRecItem.SetFilter("Replenishment System", '%1', "Replenishment System"::Assembly);
                            if Page.RunModal(Page::"Item List", lRecItem) = Action::LookupOK then begin
                                rec."Item No." := lRecItem."No.";
                                Rec.Description := lRecItem.Description;
                                Rec."Description 2" := lRecItem."Description 2";
                            end;
                        end
                        else begin
                            lRecSalesLine.Reset();
                            lRecSalesLine.SetFilter("Document Type", '%1', lRecSalesLine."Document Type"::Order);
                            lRecSalesLine.SetFilter("Document No.", '%1', Rec."Sale Order No.");
                            lRecSalesLine.SetFilter(Type, '%1', lRecSalesLine.Type::Item);
                            if Page.RunModal(Page::"NXT Item Sale Order Line", lRecSalesLine) = Action::LookupOK then begin
                                rec."Item No." := lRecSalesLine."No.";
                                Rec.Description := lRecSalesLine.Description;
                                Rec."Description 2" := lRecSalesLine."Description 2";
                            end;
                        end;


                    end;


                }

                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }

                field("Description 2"; Rec."Description 2")
                {
                    ApplicationArea = All;
                }

                field("Posting Date"; Rec."Posting Date")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }
                field("Location Code Output"; Rec."Location Code Output")
                {
                    ApplicationArea = All;
                }
                field("Location Code Consumption"; Rec."Location Code Consumption")
                {
                    ApplicationArea = All;
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = All;
                }

                field("Cal. Yield % & Cost"; Rec."Cal. Yield % & Cost")
                {
                    ApplicationArea = All;
                }

            }

            group(Summary)
            {
                Editable = Rec.Status = Rec.Status::Open;
                field("Sum Output Yield %"; Rec."Sum Output Yield %")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }
                field("Sum Cons. Qty."; Rec."Sum Cons. Qty.")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }
                field("Sum Cons. Amt."; Rec."Sum Cons. Amt.")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }
                field("Sum Output Qty."; Rec."Sum Output Qty.")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }
                field("Sum Output Amt."; Rec."Sum Output Amt.")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }
                field("Sum Cost per Unit"; Rec."Sum Cost per Unit")
                {
                    ApplicationArea = all;
                    Importance = Promoted;
                }
            }


            part(LinesConsumption; "NXT Dissect Order Consumption")
            {
                Caption = 'Line Consumption';
                ApplicationArea = Suite;
                SubPageLink = "Document No." = FIELD("No."),
                                "Journal Template Name" = FIELD("Item Template Name"),
                                "Journal Batch Name" = FIELD("Item Batch Name");
                UpdatePropagation = Both;
                Editable = Rec.Status = Rec.Status::Open;
            }

            part(LinesOutput; "NXT Dissect Order Output")
            {
                Caption = 'Line Output';
                ApplicationArea = Suite;
                SubPageLink = "Document No." = FIELD("No."),
                                "Journal Template Name" = FIELD("Item Template Name"),
                                "Journal Batch Name" = FIELD("Item Batch Name");
                UpdatePropagation = Both;
                Editable = Rec.Status = Rec.Status::Open;
            }


        }
    }

    actions
    {
        area(Processing)
        {
            group("F&unctions")
            {
                Caption = 'F&unctions';
                Image = "Action";

                action(RefreshDissectOrder)
                {
                    // ApplicationArea = Manufacturing;
                    Caption = 'Re&fresh Dissect Order';
                    Ellipsis = true;
                    Image = Refresh;
                    Promoted = true;
                    PromotedCategory = Process;
                    ToolTip = 'Calculate changes made to the Dissect Order header without involving production BOM levels. The function calculates and initiates the values of the component lines and routing lines based on the master data defined in the assigned production BOM and routing, according to the order quantity and due date on the production order''s header.';
                    Enabled = Rec.Status = Rec.Status::Open;

                    trigger OnAction()
                    var
                        lRecBOMComponent: Record "BOM Component";
                        lRecItemJournalLine: Record "Item Journal Line";
                        LineNo: Integer;
                        DocLineNo: integer;
                        Reservation: Record "Reservation Entry";
                    begin

                        if not Confirm('Do you confirm refresh dissect order', false) then
                            exit;

                        Rec.TestField("Item No.");
                        Rec.TestField("Item Template Name");
                        Rec.TestField("Item Batch Name");
                        Rec.TestField("Gen. Bus. Posting Group");
                        Rec.TestField("Location Code Consumption");
                        Rec.TestField("Location Code Output");

                        //-----------------------------------------------------
                        lRecItemJournalLine.Reset();
                        lRecItemJournalLine.SetFilter("Journal Template Name", '%1', Rec."Item Template Name");
                        lRecItemJournalLine.SetFilter("Journal Batch Name", '%1', Rec."Item Batch Name");
                        lRecItemJournalLine.SetFilter("Document No.", '%1', Rec."No.");
                        if lRecItemJournalLine.FindFirst() then begin
                            repeat
                                Reservation.Reset();
                                Reservation.SetFilter("Source Type", '%1', 83);
                                Reservation.SetFilter("Source ID", '%1', Rec."Item Template Name");
                                Reservation.SetFilter("Source Batch Name", '%1', Rec."Item Batch Name");
                                Reservation.SetFilter("Source Ref. No.", '%1', lRecItemJournalLine."Line No.");
                                if Reservation.FindFirst() then
                                    Reservation.DeleteAll(true);
                            until lRecItemJournalLine.Next = 0;
                            lRecItemJournalLine.DeleteAll(true);
                        end;
                        //-----------------------------------------------------

                        //-----------------------------------------------------
                        Clear(LineNo);
                        lRecItemJournalLine.Reset();
                        lRecItemJournalLine.SetFilter("Journal Template Name", '%1', Rec."Item Template Name");
                        lRecItemJournalLine.SetFilter("Journal Batch Name", '%1', Rec."Item Batch Name");
                        if lRecItemJournalLine.FindLast() then begin
                            LineNo := lRecItemJournalLine."Line No.";
                        end;
                        //-----------------------------------------------------

                        //-----------------------------------------------------
                        LineNo += 10000;
                        lRecItemJournalLine.Init();
                        lRecItemJournalLine."Journal Template Name" := Rec."Item Template Name";
                        lRecItemJournalLine."Journal Batch Name" := Rec."Item Batch Name";
                        lRecItemJournalLine."Line No." := LineNo;
                        lRecItemJournalLine."NXT Tab Document Line No." := GetLastDocLineno(Rec."Item Template Name", Rec."Item Batch Name", Rec."No.", true);
                        lRecItemJournalLine."NXT Production" := true;//Customize BW.WW LEK Wannarat 02-01-2025 ASB2411-0574
                        lRecItemJournalLine.Insert(true);

                        lRecItemJournalLine.Validate("Document No.", Rec."No.");
                        lRecItemJournalLine.Validate("Posting Date", Rec."Posting Date");
                        lRecItemJournalLine.Validate("Entry Type", lRecItemJournalLine."Entry Type"::"Positive Adjmt.");
                        lRecItemJournalLine.Validate("Item No.", Rec."Item No.");
                        lRecItemJournalLine.Validate("Location Code", Rec."Location Code Output");
                        lRecItemJournalLine.Validate("Gen. Bus. Posting Group", Rec."Gen. Bus. Posting Group");
                        lRecItemJournalLine.Modify(true);
                        //-----------------------------------------------------

                        Clear(lRecBOMComponent);

                        lRecBOMComponent.Reset();
                        lRecBOMComponent.SetFilter("Parent Item No.", '%1', Rec."Item No.");
                        lRecBOMComponent.SetFilter("NXT Dissect Order Type", '<>%1', lRecBOMComponent."NXT Dissect Order Type"::" ");
                        if lRecBOMComponent.FindFirst() then begin
                            repeat

                                if lRecBOMComponent."NXT Dissect Order Type" = lRecBOMComponent."NXT Dissect Order Type"::Consumption then begin
                                    LineNo += 10000;
                                    lRecItemJournalLine.Init();
                                    lRecItemJournalLine."Journal Template Name" := Rec."Item Template Name";
                                    lRecItemJournalLine."Journal Batch Name" := Rec."Item Batch Name";
                                    lRecItemJournalLine."Line No." := LineNo;
                                    lRecItemJournalLine."NXT Tab Document Line No." := GetLastDocLineno(Rec."Item Template Name", Rec."Item Batch Name", Rec."No.", false);
                                    // lRecItemJournalLine."NXT Production" := true;//Customize BW.WW LEK Wannarat 02-01-2025 ASB2411-0574
                                    lRecItemJournalLine.Insert(true);

                                    lRecItemJournalLine.Validate("Document No.", Rec."No.");
                                    lRecItemJournalLine.Validate("Posting Date", Rec."Posting Date");
                                    lRecItemJournalLine.Validate("Entry Type", lRecItemJournalLine."Entry Type"::"Negative Adjmt.");
                                    lRecItemJournalLine.Validate("Item No.", lRecBOMComponent."No.");
                                    lRecItemJournalLine.Validate("Location Code", Rec."Location Code Consumption");
                                    lRecItemJournalLine.Validate("Gen. Bus. Posting Group", Rec."Gen. Bus. Posting Group");
                                    lRecItemJournalLine.Modify(true);
                                end else begin
                                    LineNo += 10000;
                                    lRecItemJournalLine.Init();
                                    lRecItemJournalLine."Journal Template Name" := Rec."Item Template Name";
                                    lRecItemJournalLine."Journal Batch Name" := Rec."Item Batch Name";
                                    lRecItemJournalLine."Line No." := LineNo;
                                    lRecItemJournalLine."NXT Tab Document Line No." := GetLastDocLineno(Rec."Item Template Name", Rec."Item Batch Name", Rec."No.", true);
                                    lRecItemJournalLine."NXT Production" := true;//Customize BW.WW LEK Wannarat 02-01-2025 ASB2411-0574
                                    lRecItemJournalLine.Insert(true);

                                    lRecItemJournalLine.Validate("Document No.", Rec."No.");
                                    lRecItemJournalLine.Validate("Posting Date", Rec."Posting Date");
                                    lRecItemJournalLine.Validate("Entry Type", lRecItemJournalLine."Entry Type"::"Positive Adjmt.");
                                    lRecItemJournalLine.Validate("Item No.", lRecBOMComponent."No.");
                                    lRecItemJournalLine.Validate("Location Code", Rec."Location Code Output");
                                    lRecItemJournalLine.Validate("Gen. Bus. Posting Group", Rec."Gen. Bus. Posting Group");
                                    lRecItemJournalLine.Modify(true);
                                end


                            until lRecBOMComponent.Next = 0;
                        end
                        else
                            Error(StrSubstNo('Item No. %1 not set assembly BOM!', Rec."Item No."));

                    end;
                }

                action(CalYieldAndCost)
                {
                    Caption = 'Cal. Yield% And Cost';
                    Ellipsis = true;
                    Image = Calculate;
                    Promoted = true;
                    PromotedCategory = Process;
                    Enabled = Rec.Status = Rec.Status::Open;

                    trigger OnAction()
                    var
                        lRecReservationEntry: Record "Reservation Entry";
                        lRecItemLedgerEntry: Record "Item Ledger Entry";
                        lRecItemJournalLine: Record "Item Journal Line";
                        lDecSumAllocateCost: Decimal;
                        lDecSumAllocateQty: Decimal;
                        lDecUnitCost: Decimal;
                        lDecILEUnitCost: Decimal;
                        SumAmount: Decimal;
                    begin
                        CheckBeforeReleased;

                        //--หาต้นทุนสินค้าที่เบิกตาม Lot ที่เลือก--------------------------------------------------------------------------------------

                        lRecItemJournalLine.Reset();
                        lRecItemJournalLine.SetFilter("Journal Template Name", '%1', Rec."Item Template Name");
                        lRecItemJournalLine.SetFilter("Journal Batch Name", '%1', Rec."Item Batch Name");
                        lRecItemJournalLine.SetFilter("Document No.", '%1', Rec."No.");
                        lRecItemJournalLine.SetFilter("Entry Type", '%1', lRecItemJournalLine."Entry Type"::"Negative Adjmt.");
                        if lRecItemJournalLine.FindFirst() then begin
                            repeat

                                lDecUnitCost := lRecItemJournalLine."Unit Cost";
                                lDecSumAllocateQty := 0;
                                lDecSumAllocateCost := 0;

                                lRecReservationEntry.Reset();
                                lRecReservationEntry.SetFilter("Source ID", '%1', lRecItemJournalLine."Journal Template Name");
                                lRecReservationEntry.SetFilter("Source Batch Name", '%1', lRecItemJournalLine."Journal Batch Name");
                                lRecReservationEntry.SetFilter("Source Ref. No.", '%1', lRecItemJournalLine."Line No.");
                                lRecReservationEntry.SetFilter("Source Type", '%1', 83);
                                lRecReservationEntry.SetFilter("Source Subtype", '%1', 3);
                                lRecReservationEntry.SetFilter("Reservation Status", '%1', lRecReservationEntry."Reservation Status"::Prospect);
                                // lRecReservationEntry.SetFilter("", '%1',);
                                If lRecReservationEntry.FindFirst() then begin
                                    repeat

                                        lDecSumAllocateQty += lRecReservationEntry.Quantity;

                                        lRecItemLedgerEntry.Reset();
                                        lRecItemLedgerEntry.SetFilter("Item No.", '%1', lRecReservationEntry."Item No.");
                                        lRecItemLedgerEntry.SetFilter("Location Code", '%1', lRecReservationEntry."Location Code");
                                        lRecItemLedgerEntry.SetFilter("Lot No.", '%1', lRecReservationEntry."Lot No.");
                                        lRecItemLedgerEntry.SetFilter("Remaining Quantity", '>%1', 0);
                                        If lRecItemLedgerEntry.FindFirst() then begin
                                            lRecItemLedgerEntry.CalcFields("Cost Amount (Actual)");

                                            Clear(lDecILEUnitCost);
                                            If lRecItemLedgerEntry.Quantity <> 0 then
                                                lDecILEUnitCost := Round(lRecItemLedgerEntry."Cost Amount (Actual)" / lRecItemLedgerEntry.Quantity, 0.00001);

                                            lDecSumAllocateCost += (lRecReservationEntry.Quantity * lDecILEUnitCost);

                                        end;

                                    until lRecReservationEntry.Next = 0;
                                end;

                                if lDecSumAllocateQty <> 0 then
                                    lDecUnitCost := round(lDecSumAllocateCost / lDecSumAllocateQty, 0.00001);

                                lRecItemJournalLine.Validate("Unit Cost", lDecUnitCost);
                                lRecItemJournalLine.Validate("Unit Amount", lDecUnitCost);
                                lRecItemJournalLine.Modify();
                            until lRecItemJournalLine.Next = 0;
                        end;

                        //----------------------------------------------------------------------------------------


                        Rec.CalcFields("Sum Cons. Qty.");
                        Rec.CalcFields("Sum Cons. Amt.");

                        //-------------------------------------------------------------------------
                        lRecItemJournalLine.Reset();
                        lRecItemJournalLine.SetFilter("Journal Template Name", '%1', Rec."Item Template Name");
                        lRecItemJournalLine.SetFilter("Journal Batch Name", '%1', Rec."Item Batch Name");
                        lRecItemJournalLine.SetFilter("Document No.", '%1', Rec."No.");
                        lRecItemJournalLine.SetFilter("Entry Type", '%1', lRecItemJournalLine."Entry Type"::"Positive Adjmt.");
                        if lRecItemJournalLine.FindFirst() then begin
                            repeat
                                lRecItemJournalLine."NXT Yield %" := 0;
                                if Rec."Sum Cons. Qty." > 0 then
                                    lRecItemJournalLine."NXT Yield %" := Round(lRecItemJournalLine.Quantity / Rec."Sum Cons. Qty." * 100, 0.01);
                                lRecItemJournalLine.Modify();
                            until lRecItemJournalLine.Next = 0;
                        end;
                        //-------------------------------------------------------------------------


                        //-------------------------------------------------------------------------
                        Clear(lDecSumAllocateQty);
                        Clear(lDecSumAllocateCost);

                        lDecSumAllocateCost := Rec."Sum Cons. Amt.";

                        lRecItemJournalLine.Reset();
                        lRecItemJournalLine.SetFilter("Journal Template Name", '%1', Rec."Item Template Name");
                        lRecItemJournalLine.SetFilter("Journal Batch Name", '%1', Rec."Item Batch Name");
                        lRecItemJournalLine.SetFilter("Document No.", '%1', Rec."No.");
                        lRecItemJournalLine.SetFilter("Entry Type", '%1', lRecItemJournalLine."Entry Type"::"Positive Adjmt.");
                        if lRecItemJournalLine.FindFirst() then begin
                            repeat

                                if lRecItemJournalLine."NXT Costing Method" = lRecItemJournalLine."NXT Costing Method"::Standard then begin
                                    lDecSumAllocateCost -= lRecItemJournalLine.Amount;
                                end
                                else begin
                                    lDecSumAllocateQty += lRecItemJournalLine.Quantity;
                                end;

                            until lRecItemJournalLine.Next = 0;

                        end;

                        Clear(lDecUnitCost);
                        if lDecSumAllocateQty <> 0 then begin
                            lDecUnitCost := round(lDecSumAllocateCost / lDecSumAllocateQty, 0.0001);
                        end;


                        lRecItemJournalLine.Reset();
                        lRecItemJournalLine.SetFilter("Journal Template Name", '%1', Rec."Item Template Name");
                        lRecItemJournalLine.SetFilter("Journal Batch Name", '%1', Rec."Item Batch Name");
                        lRecItemJournalLine.SetFilter("Document No.", '%1', Rec."No.");
                        lRecItemJournalLine.SetFilter("Entry Type", '%1', lRecItemJournalLine."Entry Type"::"Positive Adjmt.");
                        lRecItemJournalLine.SetFilter("NXT Costing Method", '<>%1', lRecItemJournalLine."NXT Costing Method"::Standard);
                        if lRecItemJournalLine.FindFirst() then begin
                            repeat
                                lRecItemJournalLine.Validate("Unit Cost", lDecUnitCost);
                                lRecItemJournalLine.Validate("Unit Amount", lDecUnitCost);
                                lRecItemJournalLine.Modify(true);
                            until lRecItemJournalLine.Next = 0;

                        end;
                        //-------------------------------------------------------------------------
                        //
                        Rec.CalcFields("Sum Output Amt.", "Sum Cons. Amt.");
                        if Rec."Sum Output Amt." > Rec."Sum Cons. Amt." then begin
                            SumAmount := Round((Rec."Sum Output Amt." - Rec."Sum Cons. Amt."), 0.001);
                            lRecItemJournalLine.Reset();
                            lRecItemJournalLine.SetFilter("Journal Template Name", '%1', Rec."Item Template Name");
                            lRecItemJournalLine.SetFilter("Journal Batch Name", '%1', Rec."Item Batch Name");
                            lRecItemJournalLine.SetFilter("Document No.", '%1', Rec."No.");
                            lRecItemJournalLine.SetFilter("Entry Type", '%1', lRecItemJournalLine."Entry Type"::"Positive Adjmt.");
                            lRecItemJournalLine.SetFilter("NXT Costing Method", '<>%1', lRecItemJournalLine."NXT Costing Method"::Standard);
                            if lRecItemJournalLine.FindFirst() then begin
                                repeat
                                    lRecItemJournalLine.Validate("Unit Cost", Round(lRecItemJournalLine."Unit Cost" - SumAmount, 0.01));
                                    lRecItemJournalLine.Validate("Unit Amount", lRecItemJournalLine."Unit Cost");
                                    SumAmount := Round(lRecItemJournalLine."Unit Cost" - SumAmount, 0.01);
                                    lRecItemJournalLine.Modify(true);
                                until SumAmount <= 0;
                                // until lRecItemJournalLine.Next = 0;
                            end;
                        end else if Rec."Sum Output Amt." < Rec."Sum Cons. Amt." then begin//Customize BW.WW LEK Wannarat 19-12-2024 
                            SumAmount := Round((Rec."Sum Cons. Amt." - Rec."Sum Output Amt."), 0.01);
                            lRecItemJournalLine.Reset();
                            lRecItemJournalLine.SetFilter("Journal Template Name", '%1', Rec."Item Template Name");
                            lRecItemJournalLine.SetFilter("Journal Batch Name", '%1', Rec."Item Batch Name");
                            lRecItemJournalLine.SetFilter("Document No.", '%1', Rec."No.");
                            lRecItemJournalLine.SetFilter("Entry Type", '%1', lRecItemJournalLine."Entry Type"::"Positive Adjmt.");
                            lRecItemJournalLine.SetFilter("NXT Costing Method", '<>%1', lRecItemJournalLine."NXT Costing Method"::Standard);
                            if lRecItemJournalLine.FindFirst() then begin
                                lRecItemJournalLine.Validate("Unit Cost", Round(Round(lRecItemJournalLine.Amount + SumAmount, 0.01) / lRecItemJournalLine.Quantity, 0.01));
                                lRecItemJournalLine.Validate("Unit Amount", lRecItemJournalLine."Unit Cost");
                                lRecItemJournalLine.Validate(Amount, Round(lRecItemJournalLine.Amount + SumAmount, 0.01));
                                lRecItemJournalLine.Modify(true);
                            end; //Customize BW.WW LEK Wannarat 19-12-2024 
                        end;
                        //
                        Rec."Sum Cost per Unit" := round(Rec."Sum Cons. Amt." / Rec."Sum Output Qty.", 0.0001);
                        Rec."Cal. Yield % & Cost" := true;
                        Rec.Modify(true);

                        Message('Sucess Cal. Yield% And Cost!');


                    end;
                }


                group(Action21)
                {
                    Caption = 'Release';
                    Image = ReleaseDoc;
                    action(Release)
                    {
                        ApplicationArea = Suite;
                        Caption = 'Re&lease';
                        Enabled = Rec.Status = Rec.Status::Open;
                        Image = ReleaseDoc;
                        ShortCutKey = 'Ctrl+F9';
                        ToolTip = 'Release the document to the next stage of processing. You must reopen the document before you can make changes to it.';

                        trigger OnAction()
                        begin
                            Rec.TestField("Cal. Yield % & Cost");
                            CheckBeforeReleased;

                            if CostNotDiff then begin
                                Rec.Status := Rec.Status::Release;
                                Rec.CalcFields("Sum Cons. Amt.", "Sum Output Qty.");
                                Rec."Sum Cost per Unit" := round(Rec."Sum Cons. Amt." / Rec."Sum Output Qty.", 0.01);
                                Rec.Modify();
                                CurrPage.Update(false);
                            end;


                        end;
                    }
                    action(Reopen)
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Re&open';
                        Enabled = Rec.Status = Rec.Status::Release;
                        Image = ReOpen;
                        ToolTip = 'Reopen the document to change it after it has been approved. Approved documents have the Released status and must be opened before they can be changed.';

                        trigger OnAction()
                        begin
                            Rec.Status := Rec.Status::Open;
                            Rec."Cal. Yield % & Cost" := false;
                            Rec.CalcFields("Sum Cons. Amt.", "Sum Output Qty.");
                            Rec."Sum Cost per Unit" := round(Rec."Sum Cons. Amt." / Rec."Sum Output Qty.", 0.01);
                            Rec.Modify();
                            CurrPage.Update(false);
                        end;
                    }

                }



                action(Post)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'P&ost';
                    Image = PostOrder;
                    Promoted = true;
                    PromotedCategory = Process;
                    ShortCutKey = 'F9';
                    ToolTip = 'Finalize the document or journal by posting the amounts and quantities to the related accounts in your company books.';

                    Enabled = Rec.Status = Rec.Status::Release;

                    trigger OnAction()
                    var
                        lRecItemJournalLine: Record "Item Journal Line";
                        lrecItemLedgerEntry: Record "Item Ledger Entry";
                    begin



                        //-------------------------------------------------------------------------------------------
                        Rec.TestField("Cal. Yield % & Cost");

                        CheckBeforeReleased;


                        //-------------------------------------------------------------------------------------------
                        if CostNotDiff then begin
                            lRecItemJournalLine.Reset();
                            lRecItemJournalLine.SetFilter("Journal Template Name", '%1', Rec."Item Template Name");
                            lRecItemJournalLine.SetFilter("Journal Batch Name", '%1', Rec."Item Batch Name");
                            lRecItemJournalLine.SetFilter("Document No.", '%1', Rec."No.");
                            if lRecItemJournalLine.FindFirst() then begin
                                CODEUNIT.Run(CODEUNIT::"Item Jnl.-Post", lRecItemJournalLine);

                                lrecItemLedgerEntry.Reset();
                                lrecItemLedgerEntry.SetFilter("Document No.", '%1', Rec."No.");
                                If lrecItemLedgerEntry.FindFirst() then begin
                                    Rec.Status := Rec.Status::Posted;
                                    Rec.Modify();
                                    CurrPage.Update(false);
                                end;
                            end;
                        end;


                    end;
                }

                // action(Print)
                // {
                //     ApplicationArea = Basic, Suite;
                //     Caption = 'Print';
                //     Image = Print;
                //     Promoted = true;
                //     PromotedCategory = Process;
                //     // ShortCutKey = 'F9';
                //     // Enabled = Rec.Status = Rec.Status::Release;

                //     trigger OnAction()
                //     var

                //     begin


                //     end;

                // }
            }
        }
        area(Reporting)
        {
            //Customize BW.WW LEK Wannarat 21-10-2024 
            action("NXT Dissect Order")
            {
                Caption = 'NXT Dissect Order';
                Ellipsis = true;
                Image = Report;
                Promoted = true;
                PromotedCategory = Report;
                trigger OnAction()
                var
                    DissectOrder: Record "NXT Dissect Order Header";
                begin
                    DissectOrder.Reset();
                    DissectOrder.SetFilter("No.", '%1', Rec."No.");
                    if DissectOrder.FindFirst() then begin
                        Report.Run(Report::"NXT Dissect Order", true, true, DissectOrder);
                    end;
                end;
            }
            //Customize BW.WW LEK Wannarat 21-10-2024 
        }
    }

    trigger OnOpenPage()
    var
        myInt: Integer;
    begin
        Rec.CalcFields("Sum Cons. Amt.", "Sum Output Qty.");
        if Rec."Sum Output Qty." <> 0 then begin
            Rec."Sum Cost per Unit" := round(Rec."Sum Cons. Amt." / Rec."Sum Output Qty.", 0.01);
            Rec.Modify();
        end;
    end;

    procedure CheckBeforeReleased()
    var
        lRecItemJournalLine: Record "Item Journal Line";
        lRecReservationEntry: Record "Reservation Entry";
        lDecQuantityBase: Decimal;
        Item: Record Item;
    begin



        //-----------------------------------------------------------------------------------
        lRecItemJournalLine.Reset();
        lRecItemJournalLine.SetFilter("Journal Template Name", '%1', Rec."Item Template Name");
        lRecItemJournalLine.SetFilter("Journal Batch Name", '%1', Rec."Item Batch Name");
        lRecItemJournalLine.SetFilter("Document No.", '%1', Rec."No.");
        if lRecItemJournalLine.FindFirst() then begin
            repeat

                lRecItemJournalLine.TestField("Document No.");
                lRecItemJournalLine.TestField("Posting Date", Rec."Posting Date");
                lRecItemJournalLine.TestField("Gen. Bus. Posting Group", Rec."Gen. Bus. Posting Group");
                lRecItemJournalLine.TestField("Item No.");
                // lRecItemJournalLine.TestField("Location Code", Rec."Location Code");
                lRecItemJournalLine.TestField("Location Code");
                lRecItemJournalLine.TestField(Quantity);


            until lRecItemJournalLine.Next = 0;
        end;



        //-----------------------------------------------------------------------------------
        lRecItemJournalLine.Reset();
        lRecItemJournalLine.SetFilter("Journal Template Name", '%1', Rec."Item Template Name");
        lRecItemJournalLine.SetFilter("Journal Batch Name", '%1', Rec."Item Batch Name");
        lRecItemJournalLine.SetFilter("Document No.", '%1', Rec."No.");
        lRecItemJournalLine.SetFilter("Entry Type", '%1', lRecItemJournalLine."Entry Type"::"Negative Adjmt.");
        if lRecItemJournalLine.FindFirst() then begin
            repeat

                lDecQuantityBase := lRecItemJournalLine."Quantity (Base)";

                lRecReservationEntry.Reset();
                lRecReservationEntry.SetFilter("Source ID", '%1', lRecItemJournalLine."Journal Template Name");
                lRecReservationEntry.SetFilter("Source Batch Name", '%1', lRecItemJournalLine."Journal Batch Name");
                lRecReservationEntry.SetFilter("Source Ref. No.", '%1', lRecItemJournalLine."Line No.");
                lRecReservationEntry.SetFilter("Source Type", '%1', 83);
                lRecReservationEntry.SetFilter("Source Subtype", '%1', 3);
                lRecReservationEntry.SetFilter("Reservation Status", '%1', lRecReservationEntry."Reservation Status"::Prospect);
                If lRecReservationEntry.FindFirst() then begin
                    repeat
                        lDecQuantityBase += lRecReservationEntry."Quantity (Base)";
                    until lRecReservationEntry.Next = 0;
                end;

                //Customize BW.WW LEK Wannarat 17-12-2024 ASB2412-0230
                Item.Reset();
                if Item.Get(lRecItemJournalLine."Item No.") then
                    if ((lDecQuantityBase <> 0) and (Item."Item Tracking Code" <> '')) then
                        Error(StrSubstNo('Item %1 must select Lot No.!', lRecItemJournalLine."Item No."))
            //Customize BW.WW LEK Wannarat 17-12-2024 ASB2412-0230

            until lRecItemJournalLine.Next = 0;
        end;


        //-----------------------------------------------------------------------------------
        lRecItemJournalLine.Reset();
        lRecItemJournalLine.SetFilter("Journal Template Name", '%1', Rec."Item Template Name");
        lRecItemJournalLine.SetFilter("Journal Batch Name", '%1', Rec."Item Batch Name");
        lRecItemJournalLine.SetFilter("Document No.", '%1', Rec."No.");
        lRecItemJournalLine.SetFilter("Entry Type", '%1', lRecItemJournalLine."Entry Type"::"Positive Adjmt.");
        if lRecItemJournalLine.FindFirst() then begin
            repeat

                lDecQuantityBase := lRecItemJournalLine."Quantity (Base)";

                lRecReservationEntry.Reset();
                lRecReservationEntry.SetFilter("Source ID", '%1', lRecItemJournalLine."Journal Template Name");
                lRecReservationEntry.SetFilter("Source Batch Name", '%1', lRecItemJournalLine."Journal Batch Name");
                lRecReservationEntry.SetFilter("Source Ref. No.", '%1', lRecItemJournalLine."Line No.");
                lRecReservationEntry.SetFilter("Source Type", '%1', 83);
                lRecReservationEntry.SetFilter("Source Subtype", '%1', 2);
                lRecReservationEntry.SetFilter("Reservation Status", '%1', lRecReservationEntry."Reservation Status"::Prospect);
                If lRecReservationEntry.FindFirst() then begin
                    repeat
                        lDecQuantityBase -= lRecReservationEntry."Quantity (Base)";
                    until lRecReservationEntry.Next = 0;
                end;

                //Customize BW.WW LEK Wannarat 17-12-2024 ASB2412-0230
                Item.Reset();
                if Item.Get(lRecItemJournalLine."Item No.") then
                    if ((lDecQuantityBase <> 0) and (Item."Item Tracking Code" <> '')) then
                        if lDecQuantityBase <> 0 then
                            Error(StrSubstNo('Item %1 must select Lot No.!', lRecItemJournalLine."Item No."))
            //Customize BW.WW LEK Wannarat 17-12-2024 ASB2412-0230

            until lRecItemJournalLine.Next = 0;
        end;

    end;

    procedure CostNotDiff(): Boolean
    begin
        //---------------------------------------------------------------------
        Rec.CalcFields("Sum Cons. Amt.");
        Rec.CalcFields("Sum Output Amt.");
        If Rec."Sum Cons. Amt." <> Rec."Sum Output Amt." then begin
            Rec."Cal. Yield % & Cost" := false;
            Rec.Modify(true);
            Message('Please Cal. Yield% And Cost!');
            exit(false);
        end
        else
            exit(true);
        //---------------------------------------------------------------------
    end;

    procedure GetLastDocLineno(pTemplate: Code[10]; pBatch: Code[10]; p_DocNo: Code[20]; p_Positive: Boolean): Integer
    var
        ItemJournalLine: Record "Item Journal Line";
        TabLineNo: Integer;
    begin
        ItemJournalLine.Reset();
        ItemJournalLine.SetFilter("Journal Template Name", '%1', pTemplate);
        ItemJournalLine.SetFilter("Journal Batch Name", '%1', pBatch);
        ItemJournalLine.SetFilter("Document No.", '%1', p_DocNo);
        if p_Positive then
            ItemJournalLine.SetFilter("Entry Type", '%1', ItemJournalLine."Entry Type"::"Positive Adjmt.")
        else
            ItemJournalLine.SetFilter("Entry Type", '%1', ItemJournalLine."Entry Type"::"Negative Adjmt.");
        if ItemJournalLine.FindLast() then
            TabLineNo := ItemJournalLine."NXT Tab Document Line No.";

        TabLineNo += 1;
        exit(TabLineNo);
    end;

    var
    // gRecInventorySetup: Record "Inventory Setup";
}