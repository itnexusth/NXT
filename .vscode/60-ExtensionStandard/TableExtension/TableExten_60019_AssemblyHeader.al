tableextension 60019 "NXT Assembly Header" extends "Assembly Header"
{
    fields
    {
        // Add changes to table fields here
        //Customize BW.WW LEK Wannarat 18-12-2024 ASB2411-0512
        field(60000; "NXT Tumb. Cost Finished(B/kg)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60001; "NXT Tumb. Packing Yield(%)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60002; "NXT Tumb. Cost per Pack"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60003; "NXT Tumb. Cost After Yield per Pack"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        //Customize BW.WW LEK Wannarat 18-12-2024 ASB2411-0512
        //Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0001
        field(60004; "NXT Pork Material Cost Total Amt."; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60005; "NXT Pork Material Total Weight"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60006; "NXT Pork Material Cost/kg"; Decimal)
        {
            Editable = false;
            DataClassification = ToBeClassified;
        }
        field(60007; "NXT Pork Weight Before Packing(Kg)"; Decimal)
        {
            DataClassification = ToBeClassified;

            trigger OnValidate()
            var
                AssemOrderLine: Record "Assembly Line";
            begin
                Rec."NXT Pork Weight Before Packing(Pack)" := ConvertUoMWithValidation(Rec."NXT Pork Weight Before Packing(Kg)", 'KG', Rec."Unit of Measure Code", Rec."Item No.");
                Rec.Modify(true);

                if Rec."NXT Pork Weight Before Packing(Kg)" <> 0 then begin
                    if Rec."NXT Production Type" = Rec."NXT Production Type"::"Pork Cha-Shu" then begin
                        AssemOrderLine.Reset();
                        AssemOrderLine.SetFilter("Document Type", '%1', Rec."Document Type");
                        AssemOrderLine.SetFilter("Document No.", '%1', Rec."No.");
                        AssemOrderLine.SetFilter(Type, '%1', AssemOrderLine.Type::Item);
                        if AssemOrderLine.FindFirst() then
                            AssemOrderLine.CalcSums(Quantity);

                        Rec.Validate("NXT Pork Material Total Weight", AssemOrderLine.Quantity);
                        if Rec."NXT Pork Material Total Weight" <> 0 then
                            Rec.Validate("NXT Pork Yield Before Packing(%)", Rec."NXT Pork Weight Before Packing(Kg)" / Rec."NXT Pork Material Total Weight");
                        if Rec."NXT Pork Weight Before Packing(Kg)" <> 0 then
                            Rec.Validate("NXT Pork Cost Before Packing", Rec."NXT Pork Material Cost Total Amt." / Rec."NXT Pork Weight Before Packing(Kg)");
                    end;
                end;

            end;
        }
        field(60008; "NXT Pork Yield Before Packing(%)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60009; "NXT Pork Cost Before Packing"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        //Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0001
        //Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0002
        field(60010; "NXT Soup Weight After Boiling(Kg)"; Decimal)
        {
            DataClassification = ToBeClassified;
            trigger OnValidate()
            var
                AssemOrderLine: Record "Assembly Line";
            begin
                if Rec."NXT Soup Weight After Boiling(Kg)" <> 0 then begin
                    if Rec."NXT Production Type" = Rec."NXT Production Type"::"Sauce and Soup" then begin
                        AssemOrderLine.Reset();
                        AssemOrderLine.SetFilter("Document Type", '%1', Rec."Document Type");
                        AssemOrderLine.SetFilter("Document No.", '%1', Rec."No.");
                        AssemOrderLine.SetFilter(Type, '%1', AssemOrderLine.Type::Item);
                        if AssemOrderLine.FindFirst() then begin
                            AssemOrderLine.CalcSums("NXT Material Weight(Kg)");
                            if AssemOrderLine."NXT Material Weight(Kg)" <> 0 then
                                Rec.Validate("NXT Soup Yield After Boiling(%)", (Rec."NXT Soup Weight After Boiling(Kg)" / AssemOrderLine."NXT Material Weight(Kg)") * 100);
                            // if Rec."NXT Soup Yield After Boiling(%)" <> 0 then
                            //     Rec.Validate("NXT Soup Cost After Boiling(B/kg)", AssemOrderLine."Unit Cost" / Rec."NXT Soup Yield After Boiling(%)");
                            if Rec."NXT Soup Weight After Boiling(Kg)" <> 0 then
                                Rec.Validate("NXT Soup Yield Before Packing(%)", (Rec."NXT Soup Total Weight Before Packing(Kg)" / Rec."NXT Soup Weight After Boiling(Kg)") * 100);
                            if Rec."NXT Soup Yield Before Packing(%)" <> 0 then
                                Rec.Validate("NXT Soup Cost Before Packing", Rec."NXT Soup Cost After Boiling(B/kg)" / Rec."NXT Soup Yield Before Packing(%)");
                        end;
                    end;
                end;
            end;
        }
        field(60011; "NXT Soup Yield After Boiling(%)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60012; "NXT Soup Cost After Boiling(B/kg)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
            trigger OnValidate()
            var
                AssemOrderLine: Record "Assembly Line";
            begin
                if Rec."NXT Production Type" = Rec."NXT Production Type"::"Sauce and Soup" then begin
                    if Rec."NXT Soup Yield Before Packing(%)" <> 0 then
                        Rec.Validate("NXT Soup Cost Before Packing", Rec."NXT Soup Cost After Boiling(B/kg)" / Rec."NXT Soup Yield Before Packing(%)");
                end;
            end;
        }
        field(60013; "NXT Soup Total Weight Before Packing(Kg)"; Decimal)
        {
            DataClassification = ToBeClassified;
            trigger OnValidate()
            var
                AssemOrderLine: Record "Assembly Line";
            begin
                if Rec."NXT Production Type" = Rec."NXT Production Type"::"Sauce and Soup" then begin
                    Rec."NXT Soup Total Weight Before Packing(Pack)" := ConvertUoMWithValidation(Rec."NXT Soup Total Weight Before Packing(Kg)", 'KG', Rec."Unit of Measure Code", Rec."Item No.");
                    Rec.Modify(true);
                end;

                if Rec."NXT Soup Total Weight Before Packing(Kg)" <> 0 then begin
                    if Rec."NXT Production Type" = Rec."NXT Production Type"::"Sauce and Soup" then begin
                        AssemOrderLine.Reset();
                        AssemOrderLine.SetFilter("Document Type", '%1', Rec."Document Type");
                        AssemOrderLine.SetFilter("Document No.", '%1', Rec."No.");
                        AssemOrderLine.SetFilter(Type, '%1', AssemOrderLine.Type::Item);
                        if AssemOrderLine.FindFirst() then begin
                            AssemOrderLine.CalcSums(Quantity);
                            if Rec."NXT Soup Weight After Boiling(Kg)" <> 0 then
                                Rec.Validate("NXT Soup Yield Before Packing(%)", (Rec."NXT Soup Total Weight Before Packing(Kg)" / Rec."NXT Soup Weight After Boiling(Kg)") * 100);
                            if Rec."NXT Soup Finish Goods After Packing(Pack)" <> 0 then
                                Rec.Validate("NXT Soup Average Weight par Pack", Rec."NXT Soup Total Weight Before Packing(Kg)" / Rec."NXT Soup Finish Goods After Packing(Pack)");
                            if Rec."NXT Soup Yield Before Packing(%)" <> 0 then
                                Rec.Validate("NXT Soup Cost Before Packing", Rec."NXT Soup Cost After Boiling(B/kg)" / Rec."NXT Soup Yield Before Packing(%)");
                        end;
                    end;
                end;
            end;
        }
        field(60014; "NXT Soup Yield Before Packing(%)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
            trigger OnValidate()
            var
                AssemOrderLine: Record "Assembly Line";
            begin
                if Rec."NXT Production Type" = Rec."NXT Production Type"::"Sauce and Soup" then begin
                    if Rec."NXT Soup Yield Before Packing(%)" <> 0 then
                        Rec.Validate("NXT Soup Cost Before Packing", Rec."NXT Soup Cost After Boiling(B/kg)" / Rec."NXT Soup Yield Before Packing(%)");
                end;
            end;
        }
        field(60015; "NXT Soup Cost Before Packing"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60016; "NXT Soup Amount Per Pack(Kg)"; Decimal)
        {
            DataClassification = ToBeClassified;

        }
        field(60017; "NXT Soup Finish Goods After Packing(Pack)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Caption = 'NXT Soup Finish Goods After Packing';
            trigger OnValidate()
            var
                AssemOrderLine: Record "Assembly Line";
                AssemOrderHeader: Record "Assembly Header";
            begin
                Rec."NXT Soup Finish Goods After Packing(Kg)" := ConvertUoMWithValidation(Rec."NXT Soup Finish Goods After Packing(Pack)", Rec."Unit of Measure Code", 'KG', Rec."Item No.");

                if Rec."NXT Soup Finish Goods After Packing(Pack)" <> 0 then
                    Rec."NXT Soup Amount Per Pack(Kg)" := Round(Rec."NXT Soup Finish Goods After Packing(Kg)" / Rec."NXT Soup Finish Goods After Packing(Pack)", 0.01);

                Rec.Modify(true);

                if Rec."NXT Production Type" = Rec."NXT Production Type"::"Sauce and Soup" then begin
                    if Rec."NXT Soup Finish Goods After Packing(Pack)" <> 0 then begin
                        Rec.Validate("NXT Soup Average Weight par Pack", Rec."NXT Soup Total Weight Before Packing(Kg)" / Rec."NXT Soup Finish Goods After Packing(Pack)");
                        Rec.Validate("NXT Soup Cost After Packing", Rec."NXT Total Material Cost" / Rec."NXT Soup Finish Goods After Packing(Pack)");
                    end;
                    Rec.Validate(Quantity, Rec."NXT Soup Finish Goods After Packing(Pack)");
                end;
            end;
        }

        field(60018; "NXT Soup Average Weight par Pack"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60019; "NXT Soup Finish Goods Yield After Packing(%)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60020; "NXT Soup Cost After Packing"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        //Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0002
        field(60021; "NXT Production Type"; Option)
        {
            OptionMembers = " ",Assembly,"Pork Cha-Shu","Sauce and Soup",Tumbling;
            OptionCaption = ' ,Assembly,Pork Cha-Shu,Sauce and Soup,Tumbling';

        }
        field(60022; "NXT Tumb. Total Cost(B/kg)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60023; "NXT Total Material Weight(Kg)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60024; "NXT Total Material Cost"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60025; "NXT Material Cost(B/kg)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60026; "NXT Re Cal. QTY Assemblys"; Boolean)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60027; "NXT Beef Total Material Weight(Kg)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60028; "NXT Beef Total Material Cost"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60029; "NXT Beef Material Cost(B/kg)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60030; "NXT Total After Weight Cut/Trim"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60031; "NXT Pork Total Cost(B/kg)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60032; "NXT Pork Total Packing(B/kg)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60033; "NXT Tumb. Total Packing(B/kg)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60034; "NXT Pork Weight Before Packing(Pack)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
            Caption = 'NXT Pork Weight Before Packing';
        }
        field(60035; "NXT Pork Finish Goods After Packing(Pack)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = true;
            Caption = 'NXT Pork Finish Goods After Packing';

            trigger OnValidate()
            var
                myInt: Integer;
            begin
                Rec."NXT Pork Finish Goods After Packing(Kg)" := ConvertUoMWithValidation(Rec."NXT Pork Finish Goods After Packing(Pack)", Rec."Unit of Measure Code", 'KG', Rec."Item No.");
                Rec.Validate(Quantity, Rec."NXT Pork Finish Goods After Packing(Pack)");
                Rec.Modify(true);
            end;
        }
        field(60036; "NXT Pork Finish Goods After Packing(Kg)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60037; "NXT Pork Finish Goods Yield After Packing(%)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60038; "NXT Pork Cost After Packing"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60039; "NXT Tumb. Total Weight Before Packing(Kg)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = true;

            trigger OnValidate()
            var
                myInt: Integer;
            begin
                Rec."NXT Tumb. Total Weight Before Packing(Pack)" := ConvertUoMWithValidation(Rec."NXT Tumb. Total Weight Before Packing(Kg)", 'KG', Rec."Unit of Measure Code", Rec."Item No.");
                Rec.Modify(true);
            end;
        }
        field(60040; "NXT Tumb. Total Weight Before Packing(Pack)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
            Caption = 'NXT Tumb. Total Weight Before Packing';
        }
        field(60041; "NXT Tumb. Cost Before Packing"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60042; "NXT Tumb. Finish Goods After Packing(Pack)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = true;
            Caption = 'NXT Tumb. Finish Goods After Packing';
            trigger OnValidate()
            var
                myInt: Integer;
            begin
                Rec."NXT Tumb. Finish Goods After Packing(Kg)" := ConvertUoMWithValidation(Rec."NXT Tumb. Finish Goods After Packing(Pack)", Rec."Unit of Measure Code", 'KG', Rec."Item No.");
                Rec.Validate(Quantity, Rec."NXT Tumb. Finish Goods After Packing(Pack)");
                Rec.Modify(true);
            end;
        }
        field(60043; "NXT Tumb. Finish Goods After Packing(Kg)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60044; "NXT Tumb. Finish Goods Yield After Packing(%)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60045; "NXT Tumb. Cost After Packing"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60046; "NXT Soup Total Weight Before Packing(Pack)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
            Caption = 'NXT Soup Total Weight Before Packing';
        }
        field(60047; "NXT Soup Finish Goods After Packing(Kg)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
    }

    keys
    {
        // Add changes to keys here
    }

    fieldgroups
    {
        // Add changes to field groups here
    }

    var
        myInt: Integer;

    procedure ConvertUoMWithValidation(Quantity: Decimal; FromUoM: Code[10]; ToUoM: Code[10]; ItemNo: Code[20]): Decimal
    var
        ItemUoMFrom: Record "Item Unit of Measure";
        ItemUoMTo: Record "Item Unit of Measure";
        FactorFrom: Decimal;
        FactorTo: Decimal;
    begin
        if not ItemUoMFrom.Get(ItemNo, FromUoM) then
            Error('Unit of Measure %1 not found for item %2', FromUoM, ItemNo);

        if not ItemUoMTo.Get(ItemNo, ToUoM) then
            Error('Unit of Measure %1 not found for item %2', ToUoM, ItemNo);

        FactorFrom := ItemUoMFrom."Qty. per Unit of Measure";
        FactorTo := ItemUoMTo."Qty. per Unit of Measure";

        if FactorFrom = 0 then
            Error('Invalid conversion factor for %1', FromUoM);

        if FactorTo = 0 then
            Error('Invalid conversion factor for %1', ToUoM);

        exit(Quantity * (FactorFrom / FactorTo));
    end;
}