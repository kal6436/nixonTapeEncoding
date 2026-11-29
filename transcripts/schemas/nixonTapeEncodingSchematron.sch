<?xml version="1.0" encoding="UTF-8"?>
<schema xmlns:sch="http://purl.oclc.org/dsdl/schematron" queryBinding="xslt2"
    xmlns:sqf="http://www.schematron-quickfix.com/validator/process"
    xmlns="http://purl.oclc.org/dsdl/schematron">
    
    <pattern>
        <rule context="person">
            <assert test="@xml:id">
                Every person listed MUST have an id.
            </assert>
        </rule>
    </pattern> 
    
    <pattern>
        <rule context="title">
            <assert test="normalize-space(.)">
                Every title must contain text.
            </assert>
        </rule>
    </pattern> 
    
    <pattern>
        <rule context="u">
            <assert test="@who">
                Every spoken utterance must have a who attribute.
            </assert>
        </rule>
    </pattern> 
    
    <pattern>
        <rule context="persName">
            <assert test="@ref">
                Every persName must have a ref attribute. 
            </assert>
        </rule>
    </pattern> 
    
    <pattern>
        <rule context="q">
            <assert test="@who">
                Any quotes must have a who attribute.
            </assert>
        </rule>
    </pattern> 
    
    <pattern>
        <rule context="orgName">
            <assert test="@ref">
                Every orgName must have a ref attribute. 
            </assert>
        </rule>
    </pattern> 
    
    <pattern>
        <rule context="label">
            <assert test="@type">
                Each label has to have a type attribute. 
            </assert>
        </rule>
    </pattern> 
    
    <pattern>
        <rule context="location">
            <assert test="placeName">
               Location elements must have a placeName element.
            </assert>
        </rule>
    </pattern> 
    
    <pattern>
        <rule context="u">
            <assert test="normalize-space(.)">
                Every u element has to have text inside. No empty utterances.
            </assert>
        </rule>
    </pattern> 
    
    <pattern>
        <rule context="date">
            <assert test="@when">
                Each date must have a when attribute. 
            </assert>
        </rule>
    </pattern> 
    
</schema> 