page 63103 "NXT Dissect Order Card"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "NXT Dissect Order Header";
    DataCaptionExpression = Rec."No." + ' ' + Rec."Item No." + ' ' + Rec.Description + Rec."Description 2";

    layout
    {
        area(Content)
        {
            group(General)
            {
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
                field("Location Code"; Rec."Location Code")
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

            group(Sumary)
            {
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
                field("Sum Output Yield %"; Rec."Sum Output Yield %")
                {
                    ApplicationArea = All;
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
            }

            part(LinesOutput; "NXT Dissect Order Output")
            {
                Caption = 'Line Output';
                ApplicationArea = Suite;
                SubPageLink = "Document No." = FIELD("No."),
                                "Journal Template Name" = FIELD("Item Template Name"),
                                "Journal Batch Name" = FIELD("Item Batch Name");
                UpdatePropagation = Both;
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
                    begin

                        if not Confirm('Do you confirm refresh dissect order', false) then
                            exit;

                        Rec.TestField("Item No.");
                        Rec.TestField("Item Template Name");
                        Rec.TestField("Item Batch Name");
                        Rec.TestField("Location Code");

                        //-----------------------------------------------------
                        lRecItemJournalLine.Reset();
                        lRecItemJournalLine.SetFilter("Journal Template Name", '%1', Rec."Item Template Name");
                        lRecItemJournalLine.SetFilter("Journal Batch Name", '%1', Rec."Item Batch Name");
                        lRecItemJournalLine.SetFilter("Document No.", '%1', Rec."No.");
                        if lRecItemJournalLine.FindFirst() then begin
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
                        lRecItemJournalLine.Insert(true);

                        lRecItemJournalLine.Validate("Document No.", Rec."No.");
                        lRecItemJournalLine.Validate("Posting Date", Rec."Posting Date");
                        lRecItemJournalLine.Validate("Entry Type", lRecItemJournalLine."Entry Type"::"Positive Adjmt.");
                        lRecItemJournalLine.Validate("Item No.", Rec."Item No.");
                        lRecItemJournalLine.Validate("Location Code", Rec."Location Code");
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
                                    lRecItemJournalLine.Insert(true);

                                    lRecItemJournalLine.Validate("Document No.", Rec."No.");
                                    lRecItemJournalLine.Validate("Posting Date", Rec."Posting Date");
                                    lRecItemJournalLine.Validate("Entry Type", lRecItemJournalLine."Entry Type"::"Negative Adjmt.");
                                    lRecItemJournalLine.Validate("Item No.", lRecBOMComponent."No.");
                                    lRecItemJournalLine.Validate("Location Code", Rec."Location Code");
                                    lRecItemJournalLine.Modify(true);
                                end else begin
                                    LineNo += 10000;
                                    lRecItemJournalLine.Init();
                                    lRecItemJournalLine."Journal Template Name" := Rec."Item Template Name";
                                    lRecItemJournalLine."Journal Batch Name" := Rec."Item Batch Name";
                                    lRecItemJournalLine."Line No." := LineNo;
                                    lRecItemJournalLine.Insert(true);

                                    lRecItemJournalLine.Validate("Document No.", Rec."No.");
                                    lRecItemJournalLine.Validate("Posting Date", Rec."Posting Date");
                                    lRecItemJournalLine.Validate("Entry Type", lRecItemJournalLine."Entry Type"::"Positive Adjmt.");
                                    lRecItemJournalLine.Validate("Item No.", lRecBOMComponent."No.");
                                    lRecItemJournalLine.Validate("Location Code", Rec."Location Code");
                                    lRecItemJournalLine.Modify(true);
                                end


                            until lRecBOMComponent.Next = 0;
                        end
                        else
                            Error(StrSubstNo('Item No. %1 not set assembly BOM!', Rec."Item No."));

                    end;
                }

                action(CalYeildAndCost)
                {
                    Caption = 'Cal. Yeild% And Cost';
                    Ellipsis = true;
                    Image = Calculate;
                    Promoted = true;
                    PromotedCategory = Process;
                    Enabled = Rec.Status = Rec.Status::Open;

                    trigger OnAction()
                    var
                        lRecItemJournalLine: Record "Item Journal Line";
                        lDecSumAllocateCost: Decimal;
                        lDecSumAllocateQty: Decimal;
                        lDecUnitCost: Decimal;
                    begin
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
                            lDecUnitCost := round(lDecSumAllocateCost / lDecSumAllocateQty, 0.00001);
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


                        Rec."Cal. Yield % & Cost" := true;

                        Message('Sucess Cal. Yeild% And Cost!');


                    end;
                }

            }
        }
    }


    var
    // gRecInventorySetup: Record "Inventory Setup";
}