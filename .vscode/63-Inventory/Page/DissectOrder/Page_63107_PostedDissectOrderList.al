page 63107 "NXT Posted Dissect Order List"
{
    PageType = List;
    Caption = 'Posted Dissect Order List';
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "NXT Dissect Order Header";
    CardPageId = "NXT Posted Dissect Order Card";
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Editable = false;
    SourceTableView = where(Status = filter(Posted | Cancel));

    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
                field("Gen. Bus. Posting Group"; Rec."Gen. Bus. Posting Group")
                {
                    ApplicationArea = All;
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = All;
                }
                field("Posting Date"; Rec."Posting Date")
                {
                    ApplicationArea = All;
                }

                field("Item No."; Rec."Item No.")
                {
                    ApplicationArea = All;
                }

                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                }

                field("Description 2"; Rec."Description 2")
                {
                    ApplicationArea = All;
                }

                field("Location Code Output"; Rec."Location Code Output")
                {
                    ApplicationArea = All;
                }
                field("Location Code Consumption"; Rec."Location Code Consumption")
                {
                    ApplicationArea = All;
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
                }

                field("Sum Posted Cons. Qty."; Rec."Sum Posted Cons. Qty.")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }
                field("Sum Posted Cons. Amt."; Rec."Sum Posted Cons. Amt.")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }
                field("Sum Posted Output Qty."; Rec."Sum Posted Output Qty.")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }
                field("Sum Posted Output Amt."; Rec."Sum Posted Output Amt.")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }
                field("Sum Posted Output Yield %"; Rec."Sum Posted Output Yield %")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }
                field("NXT Sum Cost Amount Act"; Rec."NXT Sum Cost Amount Act")
                {
                    ApplicationArea = All;
                }
                // field("Sum Posted Diff. Amt."; Rec."Sum Posted Diff. Amt.")
                // {
                //     ApplicationArea = All;
                //     Importance = Promoted;
                // }

            }
        }
    }

    actions
    {
        area(Reporting)
        {


        }
    }

    var
        myInt: Integer;

    trigger OnAfterGetRecord()
    var
        lRecItemLedg: Record "Item Ledger Entry";
        lRecCostAmount: Decimal;
        lRecValueEntry: Record "Value Entry";
        DocNo: Code[20];
    begin
        Clear(lRecCostAmount);
        lRecItemLedg.Reset();
        lRecItemLedg.SetRange("Document No.", Rec."No.");
        if lRecItemLedg.FindFirst() then begin
            repeat
                lRecItemLedg.CalcFields("Cost Amount (Actual)");
                lRecCostAmount += lRecItemLedg."Cost Amount (Actual)";
            until lRecItemLedg.Next = 0;
            Rec."NXT Sum Cost Amount Act" := Abs(lRecCostAmount);
            Rec.Modify();
        end;

        if Rec."NXT Sum Cost Amount Act" <> 0 then
            "NXT Revaluation Auto"();
    end;

    procedure "NXT Revaluation Auto"()
    var
        lRecItemJnl: Record "Item Journal Line";
        lRecItemLedgEnt: Record "Item Ledger Entry";
        LineNo: Integer;
        DocNo: Code[20];
        UnitCostRevalue: Decimal;
        DialogProcess: Dialog;
        Items: Record Item;
        TotalQty: Decimal;
        SumAmount: Decimal;
    begin
        Rec.CalcFields("Sum Posted Cons. Amt.");
        Clear(TotalQty);
        Clear(SumAmount);

        SumAmount := Abs(Rec."Sum Posted Cons. Amt.");
        lRecItemLedgEnt.Reset();
        lRecItemLedgEnt.SetRange("Document No.", Rec."No.");
        lRecItemLedgEnt.SetRange("Entry Type", lRecItemLedgEnt."Entry Type"::"Positive Adjmt.");
        if lRecItemLedgEnt.FindFirst() then begin
            repeat
                lRecItemLedgEnt.CalcFields("Cost Amount (Actual)");
                if not Items.Get(lRecItemLedgEnt."Item No.") then
                    Items.Init();

                if Items."Costing Method" <> Items."Costing Method"::Standard then
                    TotalQty += lRecItemLedgEnt.Quantity
                else begin
                    SumAmount := SumAmount - lRecItemLedgEnt."Cost Amount (Actual)";
                end;

            until lRecItemLedgEnt.Next = 0;
        end;

        if TotalQty <> 0 then
            UnitCostRevalue := Round(SumAmount / TotalQty, 0.00001)
        else
            Error('There is nothing to revaluation');

        LineNo := 10000;
        lRecItemJnl.Reset();
        lRecItemJnl.SetRange("Journal Template Name", 'REVALUATIO');
        lRecItemJnl.SetRange("Journal Batch Name", 'AUTO');
        if lRecItemJnl.FindLast() then
            LineNo := lRecItemJnl."Line No." + 10000;

        DocNo := StrSubstNo('%1-%2', Rec."No.", Rec."NXT Count Revaluation" + 1);

        lRecItemLedgEnt.Reset();
        lRecItemLedgEnt.SetRange("Document No.", Rec."No.");
        lRecItemLedgEnt.SetRange("Entry Type", lRecItemLedgEnt."Entry Type"::"Positive Adjmt.");
        if lRecItemLedgEnt.FindFirst() then begin
            repeat
                if not Items.Get(lRecItemLedgEnt."Item No.") then
                    Items.Init();

                if Items."Costing Method" <> Items."Costing Method"::Standard then begin
                    lRecItemJnl.Init();
                    lRecItemJnl.Validate("Journal Template Name", 'REVALUATIO');
                    lRecItemJnl.Validate("Journal Batch Name", 'AUTO');
                    lRecItemJnl.Validate("Document No.", DocNo);
                    lRecItemJnl.Validate("Line No.", LineNo);
                    lRecItemJnl.Validate("Item No.", lRecItemLedgEnt."Item No.");
                    lRecItemJnl.Validate("Posting Date", Today);
                    lRecItemJnl.Validate("External Document No.", Rec."No.");
                    lRecItemJnl.Validate("Value Entry Type", lRecItemJnl."Value Entry Type"::Revaluation);
                    lRecItemJnl.Validate("Entry Type", lRecItemJnl."Entry Type"::"Positive Adjmt.");
                    lRecItemJnl.Validate("Source Code", 'REVALJNL');
                    lRecItemJnl.Validate("Applies-to Entry", lRecItemLedgEnt."Entry No.");
                    lRecItemJnl.Validate("Unit Cost (Revalued)", UnitCostRevalue);
                    lRecItemJnl.Validate("Gen. Bus. Posting Group", Rec."Gen. Bus. Posting Group");
                    lRecItemJnl.Insert();
                    LineNo += 10000;
                end;
            until lRecItemLedgEnt.Next = 0;
            Rec."NXT Count Revaluation" += 1;
            Rec.Modify();
        end;

        lRecItemJnl.Reset();
        lRecItemJnl.SetFilter("Journal Template Name", '%1', 'REVALUATIO');
        lRecItemJnl.SetFilter("Journal Batch Name", '%1', 'AUTO');
        lRecItemJnl.SetFilter("Document No.", '%1', DocNo);
        if lRecItemJnl.FindFirst() then begin
            CODEUNIT.Run(CODEUNIT::"Item Jnl.-Post", lRecItemJnl);
        end;

        UpdateSumAmtAct();
    end;

    procedure UpdateSumAmtAct()
    var
        lRecItemLedg: Record "Item Ledger Entry";
        lRecCostAmount: Decimal;
        lRecValueEntry: Record "Value Entry";
        DocNo: Code[20];
    begin
        Clear(lRecCostAmount);
        lRecItemLedg.Reset();
        lRecItemLedg.SetRange("Document No.", Rec."No.");
        if lRecItemLedg.FindFirst() then begin
            repeat
                lRecItemLedg.CalcFields("Cost Amount (Actual)");
                lRecCostAmount += lRecItemLedg."Cost Amount (Actual)";
            until lRecItemLedg.Next = 0;
            Rec."NXT Sum Cost Amount Act" := Abs(lRecCostAmount);
            Rec.Modify();
        end;
    end;

}