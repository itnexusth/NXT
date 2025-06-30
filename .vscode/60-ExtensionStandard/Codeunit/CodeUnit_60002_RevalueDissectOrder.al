
codeunit 60002 "NXT Revalue Dissect Order"
{
    trigger OnRun()
    begin
        GLSetup.Get();
        DissectHeader.Reset();
        DissectHeader.SetRange("Posting Date", GLSetup."Allow Posting From", GLSetup."Allow Posting To");
        // DissectHeader.SetFilter("NXT Sum Cost Amount Act", '<>%1', 0);
        if DissectHeader.FindFirst() then begin
            repeat
                "NXT Revaluation Auto"(DissectHeader, true);
            until DissectHeader.Next = 0;
        end;
    end;

    var
        DissectHeader: Record "NXT Dissect Order Header";
        GLSetup: Record "General Ledger Setup";

    procedure "NXT Revaluation Auto"(lrecDissectHeader: Record "NXT Dissect Order Header"; IsJobQueue: Boolean)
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
        lrecDissectHeader.CalcFields("Sum Posted Cons. Amt.");
        Clear(TotalQty);
        Clear(SumAmount);

        SumAmount := Abs(lrecDissectHeader."Sum Posted Cons. Amt.");
        lRecItemLedgEnt.Reset();
        lRecItemLedgEnt.SetRange("Document No.", lrecDissectHeader."No.");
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

        DocNo := StrSubstNo('%1-%2', lrecDissectHeader."No.", lrecDissectHeader."NXT Count Revaluation" + 1);

        lRecItemLedgEnt.Reset();
        lRecItemLedgEnt.SetRange("Document No.", lrecDissectHeader."No.");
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
                    lRecItemJnl.Validate("External Document No.", lrecDissectHeader."No.");
                    lRecItemJnl.Validate("Value Entry Type", lRecItemJnl."Value Entry Type"::Revaluation);
                    lRecItemJnl.Validate("Entry Type", lRecItemJnl."Entry Type"::"Positive Adjmt.");
                    lRecItemJnl.Validate("Source Code", 'REVALJNL');
                    lRecItemJnl.Validate("Applies-to Entry", lRecItemLedgEnt."Entry No.");
                    lRecItemJnl.Validate("Unit Cost (Revalued)", UnitCostRevalue);
                    lRecItemJnl.Validate("Gen. Bus. Posting Group", lrecDissectHeader."Gen. Bus. Posting Group");
                    lRecItemJnl.Insert();
                    LineNo += 10000;
                end;
            until lRecItemLedgEnt.Next = 0;
            lrecDissectHeader."NXT Count Revaluation" += 1;
            lrecDissectHeader.Modify();
        end;

        lRecItemJnl.Reset();
        lRecItemJnl.SetFilter("Journal Template Name", '%1', 'REVALUATIO');
        lRecItemJnl.SetFilter("Journal Batch Name", '%1', 'AUTO');
        lRecItemJnl.SetFilter("Document No.", '%1', DocNo);
        if lRecItemJnl.FindFirst() then begin
            CODEUNIT.Run(CODEUNIT::"Item Jnl.-Post", lRecItemJnl);
        end;

        UpdateSumAmtAct(lrecDissectHeader);
    end;

    procedure UpdateSumAmtAct(lrecDissectHeader: Record "NXT Dissect Order Header")
    var
        lRecItemLedg: Record "Item Ledger Entry";
        lRecCostAmount: Decimal;
        lRecValueEntry: Record "Value Entry";
        DocNo: Code[20];
    begin
        Clear(lRecCostAmount);
        lRecItemLedg.Reset();
        lRecItemLedg.SetRange("Document No.", lrecDissectHeader."No.");
        if lRecItemLedg.FindFirst() then begin
            repeat
                lRecItemLedg.CalcFields("Cost Amount (Actual)");
                lRecCostAmount += lRecItemLedg."Cost Amount (Actual)";
            until lRecItemLedg.Next = 0;
            lrecDissectHeader."NXT Sum Cost Amount Act" := Abs(lRecCostAmount);
            lrecDissectHeader.Modify();
        end;
    end;

}