#include "Key.hpp"
#include "EpsonScan2.h"

namespace epsonscan {

	class EdgeFillVolume : public Key<SDIInt> 
	{
		public:

		explicit EdgeFillVolume(IKeyDataProvider* dataProvider, ESString key) : Key<SDIInt>(dataProvider) , key_(key)
		{

		}

		std::string GetName() const override 
		{
			return key_;
		}

		void SetValue(const SDIInt& intVal) override;
		void GetValue(SDIInt& outIntVal) override;
		void GetCapability(SDICapability &capability) override;

		void Reset() override;

		ESString key_;

		ESDictionary GetEngineKeyValues() override;
	};


}//namespace epsonscan
