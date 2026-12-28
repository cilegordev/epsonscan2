#pragma once
#include "Key.hpp"
#include "EpsonScan2.h"

namespace epsonscan {

	class EdgeFill : public Key<SDIInt> 
	{
		public:

		explicit EdgeFill(IKeyDataProvider* dataProvider) : Key<SDIInt>(dataProvider) 
		{

		}

		std::string GetName() const override 
		{
			return std::string(kSDIEdgeFillKey);
		}


		bool IsProcessEdgeFill();	

		void SetValue(const SDIInt& intVal) override;
		void GetValue(SDIInt& outIntVal) override;
		void GetCapability(SDICapability &capability) override;

		void Reset() override;


		ESDictionary GetEngineKeyValues() override;
	};

}//namespace epsonscan
