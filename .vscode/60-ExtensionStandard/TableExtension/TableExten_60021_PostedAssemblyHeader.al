tableextension 60021 "NXT Posted Assembly Header" extends "Posted Assembly Header"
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
        }
        field(60002; "NXT Tumb. Cost per Pack"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60003; "NXT Tumb. Cost After Yield per Pack"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        //Customize BW.WW LEK Wannarat 18-12-2024 ASB2411-0512
        //Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0001
        field(60004; "NXT Pork Material Cost Total Amt."; Decimal)
        {
            Editable = false;
            DataClassification = ToBeClassified;
        }
        field(60005; "NXT Pork Material Total Weight"; Decimal)
        {
            Editable = false;
            DataClassification = ToBeClassified;
        }
        field(60006; "NXT Pork Material Cost/kg"; Decimal)
        {
            Editable = false;
            DataClassification = ToBeClassified;
        }
        field(60007; "NXT Pork Weight Before Packing(Kg)"; Decimal)
        {
            DataClassification = ToBeClassified;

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
        }
        field(60013; "NXT Soup Total Weight Before Packing(Kg)"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(60014; "NXT Soup Yield Before Packing(%)"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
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
}