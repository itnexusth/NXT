tableextension 60018 "NXT Assembly Line" extends "Assembly Line"
{
    fields
    {
        // Add changes to table fields here
        //Customize BW.WW LEK Wannarat 18-12-2024 ASB2411-0512
        field(60000; "NXT Tumb. Triming Wt."; Decimal)
        {
            DataClassification = ToBeClassified;
            trigger OnValidate()
            var
            begin
                if (Rec."NXT Material Weight(Kg)" <> 0) then begin
                    if Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling then
                        Rec.Validate("NXT Tumb. Triming Yield(%)", (Rec."NXT Tumb. Triming Wt." / Rec."NXT Material Weight(Kg)") * 100);
                end;
            end;
        }
        field(60001; "NXT Tumb. Triming Yield(%)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60002; "NXT Tumb. Tumbling Wt."; Decimal)
        {
            DataClassification = ToBeClassified;
            trigger OnValidate()
            var
            begin
                if (Rec."NXT Material Weight(Kg)" <> 0) then begin
                    if Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling then
                        Rec.Validate("NXT Tumb. Tumbling Yield(%)", (Rec."NXT Tumb. Tumbling Wt." / Rec."NXT Material Weight(Kg)") * 100);
                end;
            end;
        }
        field(60003; "NXT Tumb. Tumbling Yield(%)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60004; "NXT Tumb. Cutting Wt."; Decimal)
        {
            DataClassification = ToBeClassified;
            trigger OnValidate()
            var
                AssemHeader: Record "Assembly Header";
                AssemLineSumAll: Record "Assembly Line";
                AssemLineSumItem: Record "Assembly Line";
            begin
                if Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling then begin
                    if (Rec."NXT Material Weight(Kg)" <> 0) then
                        Rec.Validate("NXT Tumb. Cutting Yield(%)", (Rec."NXT Tumb. Cutting Wt." / Rec."NXT Material Weight(Kg)") * 100);

                    AssemHeader.Reset();
                    AssemHeader.SetFilter("Document Type", '%1', Rec."Document Type");
                    AssemHeader.SetFilter("No.", '%1', Rec."Document No.");
                    if AssemHeader.FindFirst() then begin
                        AssemLineSumAll.Reset();
                        AssemLineSumAll.SetFilter("Document Type", '%1', Rec."Document Type");
                        AssemLineSumAll.SetFilter("Document No.", '%1', Rec."Document No.");
                        if AssemLineSumAll.FindFirst() then begin
                            AssemLineSumAll.CalcSums("Cost Amount");
                            if Rec."NXT Tumb. Cutting Wt." <> 0 then
                                AssemHeader.Validate("NXT Tumb. Total Cost(B/kg)", AssemLineSumAll."Cost Amount" / Rec."NXT Tumb. Cutting Wt.");
                        end;

                        AssemLineSumItem.Reset();
                        AssemLineSumItem.SetFilter("Document Type", '%1', Rec."Document Type");
                        AssemLineSumItem.SetFilter("Document No.", '%1', Rec."Document No.");
                        AssemLineSumItem.SetFilter(Type, '%1', AssemLineSumItem.Type::Item);
                        if AssemLineSumItem.FindFirst() then begin
                            AssemLineSumItem.CalcSums("Cost Amount");
                            if Rec."NXT Tumb. Cutting Wt." <> 0 then
                                AssemHeader.Validate("NXT Tumb. Cost Finished(B/kg)", AssemLineSumItem."Cost Amount" / Rec."NXT Tumb. Cutting Wt.");
                        end;

                        AssemHeader.Validate("NXT Tumb. Cost per Pack", AssemHeader."NXT Tumb. Total Cost(B/kg)" / 2);
                        AssemHeader.Modify;
                    end;
                end;
            end;
        }
        field(60005; "NXT Tumb. Cutting Yield(%)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        //Customize BW.WW LEK Wannarat 18-12-2024 ASB2411-0512
        //Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0001
        field(60006; "NXT Pork Weight After Cut/Trim"; Decimal)
        {
            DataClassification = ToBeClassified;
            Caption = 'NXT Pork Weight After Cutting/Trimming';

            trigger OnValidate()
            begin
                if "NXT Pork Weight After Cut/Trim" <> 0 then begin
                    if Rec."NXT Production Type" = Rec."NXT Production Type"::"Pork Cha-Shu" then begin
                        Rec.Validate("NXT Pork Cutting Yield(%)", (Rec."NXT Pork Weight After Cut/Trim" / Rec."NXT Material Weight(Kg)") * 100);
                        Rec.Validate("NXT Pork Cost/Kg After Cutting", Rec."NXT Material Cost" / Rec."NXT Pork Weight After Cut/Trim");
                        Rec.Validate("NXT Pork RM Meat", true);
                    end;
                end else begin
                    if Rec."NXT Production Type" = Rec."NXT Production Type"::"Pork Cha-Shu" then begin
                        Rec.Validate("NXT Pork Cutting Yield(%)", 0);
                        Rec.Validate("NXT Pork Cost/Kg After Cutting", 0);
                        Rec.Validate("NXT Pork RM Meat", false);
                    end;
                end;
            end;
        }
        field(60007; "NXT Pork Cutting Yield(%)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60008; "NXT Pork Cost/Kg After Cutting"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        //Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0001
        //Customize BW.WW LEK Wannarat 19-12-2024 
        field(60009; "NXT Production Type"; Option)
        {
            OptionMembers = " ",Assembly,"Pork Cha-Shu","Sauce and Soup",Tumbling;
            OptionCaption = ' ,Assembly,Pork Cha-Shu,Sauce and Soup,Tumbling';
        }
        field(60010; "NXT Material Weight(Kg)"; Decimal)
        {
            DataClassification = ToBeClassified;
            DecimalPlaces = 0 : 3;

            trigger OnValidate()
            var
                AssemLine: Record "Assembly Line";
                AssemHeader: Record "Assembly Header";
            begin
                Rec.Validate("NXT Material Cost", Rec."NXT Material Weight(Kg)" * Rec."Unit Cost");

                AssemLine.Reset();
                AssemLine.SetFilter("Document Type", '%1', Rec."Document Type");
                AssemLine.SetFilter("No.", '%1', Rec."Document No.");
                AssemLine.SetFilter(Type, '%1', AssemLine.Type::Item);
                if AssemLine.FindFirst() then begin
                    AssemLine.CalcSums("NXT Material Weight(Kg)", "NXT Material Cost");

                    AssemHeader.Reset();
                    AssemHeader.SetFilter("Document Type", '%1', Rec."Document Type");
                    AssemHeader.SetFilter("No.", '%1', Rec."Document No.");
                    if AssemHeader.FindFirst() then begin
                        AssemHeader.Validate("NXT Total Material Weight(Kg)", AssemLine."NXT Material Weight(Kg)");
                        AssemHeader.Validate("NXT Total Material Cost", AssemLine."NXT Material Cost");
                    end;
                end;
            end;
        }
        field(60011; "NXT Material Cost"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60012; "NXT Pork RM Meat"; Boolean)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        //Customize BW.WW LEK Wannarat 19-12-2024 

        //Customize BW Mongkol.T 20-02-2025 ASB2502-0243
        field(62013; "NXT Cutting Wt.(KG)"; Decimal)
        {
            DataClassification = ToBeClassified;
            DecimalPlaces = 0 : 3;
            trigger OnValidate()
            var
            begin
                if (Rec."NXT Material Weight(Kg)" <> 0) then begin
                    if Rec."NXT Production Type" = Rec."NXT Production Type"::Assembly then
                        Rec.Validate("NXT Cutting Yield(%)", Round((Rec."NXT Cutting Wt.(KG)" / Rec."NXT Material Weight(Kg)") * 100, 0.001));
                end;
            end;
        }
        field(62014; "NXT Cutting Yield(%)"; Decimal)
        {
            DataClassification = ToBeClassified;
            DecimalPlaces = 0 : 3;
            Editable = false;
        }
        //Customize BW Mongkol.T 20-02-2025 ASB2502-0243
    }

    keys
    {
        // Add changes to keys here
    }

    fieldgroups
    {
        // Add changes to field groups here
    }
    trigger OnAfterInsert()
    var
        AssemblyHeader: Record "Assembly Header";
    begin
        AssemblyHeader.Reset();
        AssemblyHeader.SetFilter("Document Type", '%1', Rec."Document Type");
        AssemblyHeader.SetFilter("No.", '%1', Rec."Document No.");
        if AssemblyHeader.FindFirst() then begin
            Rec.Validate("NXT Production Type", AssemblyHeader."NXT Production Type");
            Rec.Modify();
        end;
    end;

    trigger OnBeforeModify()
    var
        AssemblyHeader: Record "Assembly Header";
    begin
        AssemblyHeader.Reset();
        AssemblyHeader.SetFilter("Document Type", '%1', Rec."Document Type");
        AssemblyHeader.SetFilter("No.", '%1', Rec."Document No.");
        if AssemblyHeader.FindFirst() then begin
            AssemblyHeader.CalcSums("NXT Total Material Weight(Kg)");
        end;
    end;

    var
        StytesPork: text[100];
        StytesTumbling: text[100];
        StytesSoup: text[100];
        ShowAssembly, ShowSoupMode, ShowTumbling, ShowPork : Boolean;
}