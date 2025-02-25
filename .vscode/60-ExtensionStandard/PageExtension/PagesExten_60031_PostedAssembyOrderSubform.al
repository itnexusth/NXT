pageextension 60031 "NXT Posted Assembly Order Sub." extends "Posted Assembly Order Subform"
{
    layout
    {
        // Add changes to page layout here
        addafter(Quantity)
        {
            field("NXT Material Weight(Kg)"; Rec."NXT Material Weight(Kg)")
            {
                // Visible = ShowSoupMode;
                ApplicationArea = All;
                ShowMandatory = Rec."NXT Production Type" = Rec."NXT Production Type"::"Sauce and Soup";
                Editable = false;
                Style = Unfavorable;
            }
            field("NXT Material Cost"; Rec."NXT Material Cost")
            {
                // Visible = ShowSoupMode;
                ApplicationArea = All;
                ShowMandatory = Rec."NXT Production Type" = Rec."NXT Production Type"::"Sauce and Soup";
                Editable = false;
                Style = Unfavorable;
            }


        }
        addafter("Cost Amount")
        {
            // Customize BW.WW LEK Wannarat 18-12-2024 ASB2411-0512
            field("NXT Tumb. Triming Wt."; Rec."NXT Tumb. Triming Wt.")
            {
                // Visible = ShowTumbling;
                ApplicationArea = All;
                ShowMandatory = Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling;
                Editable = false;
                StyleExpr = StytesTumbling;
            }
            field("NXT Tumb. Triming Yield(%)"; Rec."NXT Tumb. Triming Yield(%)")
            {
                // Visible = ShowTumbling;
                ApplicationArea = All;
                ShowMandatory = Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling;
                Editable = false;
                StyleExpr = StytesTumbling;
            }
            field("NXT Tumb. Tumbling Wt."; Rec."NXT Tumb. Tumbling Wt.")
            {
                // Visible = ShowTumbling;
                ApplicationArea = All;
                ShowMandatory = Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling;
                Editable = false;
                StyleExpr = StytesTumbling;
            }
            field("NXT Tumb. Tumbling Yield(%)"; Rec."NXT Tumb. Tumbling Yield(%)")
            {
                // Visible = ShowTumbling;
                ApplicationArea = All;
                ShowMandatory = Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling;
                Editable = false;
                StyleExpr = StytesTumbling;
            }
            field("NXT Tumb. Cutting Wt."; Rec."NXT Tumb. Cutting Wt.")
            {
                // Visible = ShowTumbling;
                ApplicationArea = All;
                ShowMandatory = Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling;
                Editable = false;
                StyleExpr = StytesTumbling;
            }
            field("NXT Tumb. Cutting Yield(%)"; Rec."NXT Tumb. Cutting Yield(%)")
            {
                // Visible = ShowTumbling;
                ApplicationArea = All;
                ShowMandatory = Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling;
                Editable = false;
                StyleExpr = StytesTumbling;
            }
            //Customize BW.WW LEK Wannarat 18-12-2024 ASB2411-0512
            //Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0001  
            field("NXT Pork Weight After Cut/Trim"; Rec."NXT Pork Weight After Cut/Trim")
            {
                // Visible = ShowPork;
                ApplicationArea = all;
                ShowMandatory = Rec."NXT Production Type" = Rec."NXT Production Type"::"Pork Cha-Shu";
                Editable = false;
                StyleExpr = StytesPork;
            }
            field("NXT Pork Cutting Yield(%)"; Rec."NXT Pork Cutting Yield(%)")
            {
                // Visible = ShowPork;
                ApplicationArea = All;
                ShowMandatory = Rec."NXT Production Type" = Rec."NXT Production Type"::"Pork Cha-Shu";
                Editable = false;
                StyleExpr = StytesPork;
            }
            field("NXT Pork Cost/Kg After Cutting"; Rec."NXT Pork Cost/Kg After Cutting")
            {
                // Visible = ShowPork;
                ApplicationArea = All;
                ShowMandatory = Rec."NXT Production Type" = Rec."NXT Production Type"::"Pork Cha-Shu";
                Editable = false;
                StyleExpr = StytesPork;
            }
            field("NXT Pork RM Meat"; Rec."NXT Pork RM Meat")
            {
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
                Editable = false;
            }
            field("NXT Cutting Yield(%)"; Rec."NXT Cutting Yield(%)")
            {
                Visible = ShowAssembly;
                ApplicationArea = All;
                StyleExpr = StytesAssembly;
                Editable = false;
            }
            //Customize BW Mongkol.T 20-02-2025 ASB2502-0243
        }
    }

    actions
    {
        // Add changes to page actions here
    }

    trigger OnAfterGetRecord()
    var
        myInt: Integer;
    begin
        // if Rec."NXT Production Type" = Rec."NXT Production Type"::"Pork Cha-Shu" then
        //     StytesPork := 'Unfavorable';
        // if Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling then
        //     StytesTumbling := 'Unfavorable';
        // if ((Rec."NXT Production Type" = Rec."NXT Production Type"::"Sauce and Soup") and (Rec.Type = Rec.Type::Item)) then
        //     StytesSoup := 'Unfavorable';

        Clear(StytesPork);
        Clear(StytesAssembly);
        Clear(StytesTumbling);
        Clear(StytesSoup);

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

    var
        AssemOrder: Record "Posted Assembly Header";
        StytesPork: text[100];
        StytesTumbling: text[100];
        StytesSoup: text[100];
        StytesAssembly: text[100];
        ShowAssembly, ShowSoupMode, ShowTumbling, ShowPork : Boolean;
}