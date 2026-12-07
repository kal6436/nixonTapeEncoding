<?xml version="1.0" encoding="UTF-8"?>
<schema xmlns="http://purl.oclc.org/dsdl/schematron" queryBinding="xslt3"
    xmlns:tei="http://www.tei-c.org/ns/1.0"
    xmlns:sqf="http://www.schematron-quickfix.com/validator/process">
    <ns uri="http://www.tei-c.org/ns/1.0" prefix="tei"/> 
    
    <pattern id="dateRules">
        <rule context="tei:date">
            <assert test="@when">
                Each date must have a when attribute. 
            </assert>
        </rule>
        <rule context="tei:recordingStmt//tei:date/@when">
           <assert test="xs:date(.) gt xs:date('1969-12-31') and xs:date(.) lt xs:date('1974-01-01') ">
               Dates must be between 1971 and 1973.
           </assert>
            <!--ebb and mrp: We found we had to test the @date attribute directly as the context,
            and that we had to prepare two "border" dates, and treat them as quoted strings
            just like this. -->
        </rule>
    </pattern>
    <pattern>
        <rule context="tei:person">
            <assert test="@xml:id">
                Every person listed MUST have an xml:id.
            </assert>
        </rule>
    </pattern> 
    
    <pattern>
        <rule context="tei:title">
            <assert test="normalize-space(.)">
                Every title must contain text. Title elements can not be empty. 
            </assert>
        </rule>
    </pattern> 
    
    <pattern>
        <rule context="tei:u">
            <assert test="@who">
                Every spoken utterance must have a who attribute.
            </assert>
            <assert test="normalize-space(.) or tei:gap">
                Every u element has to have text inside. No empty utterances, unless
                there is a gap element to mark it's unreadable.
            </assert>
        </rule>
    </pattern> 
  
    
    <pattern>
        <rule context="tei:persName[not(parent::tei:person)] | tei:orgName[not(parent::tei:org)]">
            <assert test="@ref">
                Every persName AND orgName must have a ref attribute. 
            </assert>
        </rule>
    </pattern> 
    
    <pattern>
        <rule context="tei:q">
            <assert test="@who">
                Any quotes must have a who attribute.
            </assert>
        </rule>
    </pattern> 
    
    <pattern>
        <rule context="tei:label">
            <assert test="@type">
                Each label has to have a type attribute. 
            </assert>
        </rule>
    </pattern> 
    
    <pattern>
        <rule context="tei:location">
            <assert test="tei:placeName">
                Location elements must have a placeName element.
            </assert>
        </rule>
    </pattern> 
 
</schema>