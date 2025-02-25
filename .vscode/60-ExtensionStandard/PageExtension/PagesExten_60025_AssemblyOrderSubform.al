pageextension 60025 "NXT Assembly Order Subform" extends "Assembly Order Subform"
{
    layout
    {
        // Add changes to page layout here
        addafter(Quantity)
        {
            field("NXT Production Type"; Rec."NXT Production Type")
            {
                ApplicationArea = All;
                Visible = false;
                trigger OnValidate()
                begin
                    CurrPage.Update();
                end;
            }
            //Customize BW.WW LEK Wannarat 19-12-2024 
            field("NXT Material Weight(Kg)"; Rec."NXT Material Weight(Kg)")
            {
                ApplicationArea = All;
                ShowMandatory = Rec."NXT Production Type" = Rec."NXT Production Type"::"Sauce and Soup";
                Editable = Rec.Type = Rec.Type::Item;
                Style = Unfavorable;
            }
            field("NXT Material Cost"; Rec."NXT Material Cost")
            {
                ApplicationArea = All;
                ShowMandatory = Rec."NXT Production Type" = Rec."NXT Production Type"::"Sauce and Soup";
                Editable = false;
                Style = Unfavorable;
            }
            //Customize BW.WW LEK Wannarat 19-12-2024 
            // Customize BW.WW LEK Wannarat 18-12-2024 ASB2411-0512
            field("NXT Tumb. Triming Wt."; Rec."NXT Tumb. Triming Wt.")
            {
                Visible = ShowTumbling;
                ApplicationArea = All;
                ShowMandatory = Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling;
                Editable = (Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling) and (Rec.Type = Rec.Type::Item);
                StyleExpr = StytesTumbling;
            }
            field("NXT Tumb. Triming Yield(%)"; Rec."NXT Tumb. Triming Yield(%)")
            {
                Visible = ShowTumbling;
                ApplicationArea = All;
                ShowMandatory = Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling;
                Editable = false;
                StyleExpr = StytesTumbling;
            }
            field("NXT Tumb. Tumbling Wt."; Rec."NXT Tumb. Tumbling Wt.")
            {
                Visible = ShowTumbling;
                ApplicationArea = All;
                ShowMandatory = Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling;
                Editable = (Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling) and (Rec.Type = Rec.Type::Item);
                StyleExpr = StytesTumbling;
            }
            field("NXT Tumb. Tumbling Yield(%)"; Rec."NXT Tumb. Tumbling Yield(%)")
            {
                Visible = ShowTumbling;
                ApplicationArea = All;
                ShowMandatory = Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling;
                Editable = false;
                StyleExpr = StytesTumbling;
            }
            field("NXT Tumb. Cutting Wt."; Rec."NXT Tumb. Cutting Wt.")
            {
                Visible = ShowTumbling;
                ApplicationArea = All;
                ShowMandatory = Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling;
                Editable = (Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling) and (Rec.Type = Rec.Type::Item);
                StyleExpr = StytesTumbling;
            }
            field("NXT Tumb. Cutting Yield(%)"; Rec."NXT Tumb. Cutting Yield(%)")
            {
                // Visible = Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling;
                Visible = ShowTumbling;
                ApplicationArea = All;
                ShowMandatory = Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling;
                Editable = false;
                StyleExpr = StytesTumbling;
            }
            //Customize BW.WW LEK Wannarat 18-12-2024 ASB2411-0512

            //Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0001  
            field("NXT Pork Weight After Cut/Trim"; Rec."NXT Pork Weight After Cut/Trim")
            {
                Visible = ShowPork;
                ApplicationArea = all;
                ShowMandatory = Rec."NXT Production Type" = Rec."NXT Production Type"::"Pork Cha-Shu";
                Editable = (Rec."NXT Production Type" = Rec."NXT Production Type"::"Pork Cha-Shu") and (Rec.Type = Rec.Type::Item);
                StyleExpr = StytesPork;
            }
            field("NXT Pork Cutting Yield(%)"; Rec."NXT Pork Cutting Yield(%)")
            {
                Visible = ShowPork;
                ApplicationArea = All;
                ShowMandatory = Rec."NXT Production Type" = Rec."NXT Production Type"::"Pork Cha-Shu";
                Editable = false;
                StyleExpr = StytesPork;
            }
            field("NXT Pork Cost/Kg After Cutting"; Rec."NXT Pork Cost/Kg After Cutting")
            {
                Visible = ShowPork;
                ApplicationArea = All;
                ShowMandatory = Rec."NXT Production Type" = Rec."NXT Production Type"::"Pork Cha-Shu";
                Editable = false;
                StyleExpr = StytesPork;
            }
            field("NXT Pork RM Meat"; Rec."NXT Pork RM Meat")
            {
                Visible = ShowPork;
                ApplicationArea = All;
                Editable = false;
            }
            //Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0001

            //Customize BW Mongkol.T 20-02-2025 ASB2502-0243
            field("NXT Cutting Wt.(KG)"; Rec."NXT Cutting Wt.(KG)")
            {
                Visible = ShowAssembly;
                ApplicationArea = All;
                StyleExpr = StytesAssembly;
            }
            field("NXT Cutting Yield(%)"; Rec."NXT Cutting Yield(%)")
            {
                Visible = ShowAssembly;
                ApplicationArea = All;
                StyleExpr = StytesAssembly;
            }
            //Customize BW Mongkol.T 20-02-2025 ASB2502-0243

        }
    }

    actions
    {
        // Add changes to page actions here
    }

    trigger OnAfterGetRecord()
    begin
        Clear(StytesPork);
        Clear(StytesAssembly);
        Clear(StytesTumbling);
        Clear(StytesSoup);

        // if Rec."NXT Production Type" = Rec."NXT Production Type"::"Pork Cha-Shu" then
        //     StytesPork := 'Unfavorable';
        // if Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling then
        //     StytesTumbling := 'Unfavorable';
        // if ((Rec."NXT Production Type" = Rec."NXT Production Type"::"Sauce and Soup") and (Rec.Type = Rec.Type::Item)) then
        //     StytesSoup := 'Unfavorable';

        case Rec."NXT Production Type" of
            Rec."NXT Production Type"::"Pork Cha-Shu":
                begin
                    StytesPork := 'Unfavorable';
                    ShowAssembly := false;
                    ShowPork := true;
                    ShowSoupMode := false;
                    ShowTumbling := false;
                end;
            Rec."NXT Production Type"::Assembly:
                begin
                    StytesAssembly := 'Unfavorable';
                    ShowAssembly := true;
                    ShowPork := false;
                    ShowSoupMode := false;
                    ShowTumbling := false;
                end;
            Rec."NXT Production Type"::"Sauce and Soup":
                begin
                    StytesSoup := 'Unfavorable';
                    ShowAssembly := false;
                    ShowPork := false;
                    ShowSoupMode := true;
                    ShowTumbling := false;
                end;
            Rec."NXT Production Type"::Tumbling:
                begin
                    StytesTumbling := 'Unfavorable';
                    ShowAssembly := false;
                    ShowPork := false;
                    ShowSoupMode := false;
                    ShowTumbling := true;
                end;
        end;
    end;

    trigger OnModifyRecord(): Boolean
    var
        AssemOrderLine: Record "Assembly Line";
        AssemOrderHeader: Record "Assembly Header";
    begin
        AssemOrderHeader.Reset();
        AssemOrderHeader.SetFilter("Document Type", '%1', Rec."Document Type");
        AssemOrderHeader.SetFilter("No.", '%1', Rec."Document No.");
        if AssemOrderHeader.FindFirst() then begin
            if AssemOrderHeader."NXT Re Cal. QTY Assemblys" then
                AssemOrderHeader."NXT Re Cal. QTY Assemblys" := false;
            AssemOrderHeader.Modify;
        end;
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        myInt: Integer;
    begin
        CurrPage.Update(false);
    end;

    var
        StytesPork: text[100];
        StytesTumbling: text[100];
        StytesSoup: text[100];
        StytesAssembly: text[100];
        ShowAssembly, ShowSoupMode, ShowTumbling, ShowPork : Boolean;
}