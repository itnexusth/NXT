
report 63007 "NXT Pork Cha-Shu Report"
{
    RDLCLayout = '.\.vscode\63-Inventory\ReportDesigner\Report_63007_PorkChaShuReport.rdl';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;

    dataset
    {
        dataitem("Assembly Header"; "Assembly Header")
        {
            DataItemTableView = where("NXT Production Type" = filter("Pork Cha-Shu"));
            column(No_; "No.") { }
            column(Description; Description) { }
            column(ComInfo_Text_1; ComInfo_Text[1]) { }
            column(USERID; _USERID) { }
            column(CheckProduct; CheckProduct) { }
            column(NXT_Pork_Material_Cost_Total_Amt_; "NXT Pork Material Cost Total Amt.") { }
            column(NXT_Pork_Material_Total_Weight; "NXT Pork Material Total Weight") { }
            column(NXT_Pork_Material_Cost_kg; "NXT Pork Material Cost/kg") { }
            column(NXT_Pork_Weight_After_Packing_kg_; "NXT Pork Weight Before Packing(Kg)") { }
            column(NXT_Pork_Yield_After_Packing___; "NXT Pork Yield Before Packing(%)") { }
            column(NXT_Pork_Cost_After_Packing; "NXT Pork Cost Before Packing") { }
            column(NXT_Material_Cost_B_kg_; "NXT Material Cost(B/kg)") { }
            column(NXT_Pork_Total_Cost_B_kg_; "NXT Pork Total Cost(B/kg)") { }

            dataitem("Assembly Line RM Meat"; "Assembly Line")
            {
                DataItemLink = "Document Type" = field("Document Type"), "Document No." = field("No.");
                DataItemTableView = sorting("Document type", "Document No.", "Line No.") where(Type = filter(Item), "NXT Pork RM Meat" = filter(true));
                column(Meat_Material; Description) { }
                column(Meat_MaterialNo_; "No.") { }
                column(Meat_Unit_Cost; "Unit Cost") { }
                column(Meat_Cost_Amount; "NXT Material Cost") { }
                column(Meat_Material_Weight_kg_; "NXT Material Weight(Kg)") { }
                column(Meat_Pork_Weight_After_Cut_Trim; "NXT Pork Weight After Cut/Trim") { }
                column(Meat_Pork_Cutting_Yield___; "NXT Pork Cutting Yield(%)") { }
                column(Meat_Pork_Cost_Kg_After_Cutting; "NXT Pork Cost/Kg After Cutting") { }
                column(MeatLine_No_; "Line No.") { }
            }
            dataitem("Assembly Line RM Sauce"; "Assembly Line")
            {
                DataItemLink = "Document Type" = field("Document Type"), "Document No." = field("No.");
                DataItemTableView = sorting("Document type", "Document No.", "Line No.") where(Type = filter(Item), "NXT Pork RM Meat" = filter(false));
                column(Sauce_Material; Description) { }
                column(Sauce_MaterialNo_; "No.") { }
                column(Sauce_Unit_Cost; "Unit Cost") { }
                column(Sauce_Cost_Amount; "NXT Material Cost") { }
                column(Sauce_Material_Weight_kg_; "NXT Material Weight(Kg)") { }
                column(SauceLine_No_; "Line No.") { }
            }
            dataitem("Assembly Line Resource"; "Assembly Line")
            {
                DataItemLink = "Document Type" = field("Document Type"), "Document No." = field("No.");
                DataItemTableView = sorting("Document type", "Document No.", "Line No.") where(Type = filter(Resource));
                column(Resource_Material; Description) { }
                column(Resource_MaterialNo_; "No.") { }
                column(Resource_Unit_Cost; "Unit Cost") { }
                column(LineNo; LineNo) { }
                column(ResourceLine_No_; "Line No.") { }

                trigger OnAfterGetRecord()
                var
                    myInt: Integer;
                begin
                    if "Assembly Line Resource".Description <> '' then
                        LineNo += 1;
                end;
            }
            trigger OnAfterGetRecord()
            var
                AssemblyOrderline: Record "Assembly Line";
            begin
                AssemblyOrderline.Reset();
                AssemblyOrderline.SetFilter("Document Type", '%1', "Assembly Header"."Document Type");
                AssemblyOrderline.SetFilter("Document No.", '%1', "Assembly Header"."No.");
                AssemblyOrderline.SetFilter(Type, '%1', AssemblyOrderline.Type::Resource);
                if AssemblyOrderline.FindFirst() then
                    CheckProduct := true;
            end;
        }

    }

    trigger OnPreReport()
    var
        myInt: Integer;
    begin
        FunctionCenter."BWK CompanyInformation"(ComInfo_Text, false);
        _USERID := UserId;
        _USERID := FunctionCenterII."BWK GetName"(_USERID);
    end;

    var
        FunctionCenter: Codeunit "BWK Function Center";
        FunctionCenterII: Codeunit "BWK Function Center II";
        ComInfo_Text: Array[10] of Text[250];
        _USERID: Text[50];
        CheckProduct: Boolean;
        LineNo: Integer;

}
//Customize BW.WW LEK Wannarat 21-10-2024 ASB2410-0297