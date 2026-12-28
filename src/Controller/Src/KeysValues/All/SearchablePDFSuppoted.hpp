#include "Key.hpp"
#include "EpsonScan2.h"
#include "SearchablePDFPlugin.hpp"
//#include "GetOrientation.hpp"

namespace epsonscan {

	class SearchablePDFSuppoted : public Key<SDIInt> 
	{
		public:

		explicit SearchablePDFSuppoted(IKeyDataProvider* dataProvider) : Key<SDIInt>(dataProvider)
		{

		}

		std::string GetName() const override 
		{
			return kSDISearchablePDFSuppotedKey;
		}

		void SetValue(const SDIInt& intVal) override
        {
            
        }

		void GetValue(SDIInt& outIntVal) override
        {
            outIntVal = SearchablePDFPlugin::IsAvailable() &&  GetOrientation::IsPluginAvailable();
        }

		void GetCapability(SDICapability &capability) override
        {    
        	SetDefaultListCapability(capability);
			if (SearchablePDFPlugin::IsAvailable() &&  GetOrientation::IsPluginAvailable())
			{
				capability.supportLevel = kSDISupportLevelAvailable;
			}else{
				capability.supportLevel = kSDISupportLevelNone;
			}
        }

		void Reset() override
        {
        }

		ESDictionary GetEngineKeyValues() override
        {
            auto dict =  ESDictionary();
            return dict;
        }
	};

}//epsonscan